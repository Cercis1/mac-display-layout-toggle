#import <ApplicationServices/ApplicationServices.h>
#import <Carbon/Carbon.h>
#import <Cocoa/Cocoa.h>
#import <math.h>
#import <stdbool.h>
#import <stdio.h>
#import <stdlib.h>
#import <string.h>
#import <limits.h>
#import <mach-o/dyld.h>
#import <pwd.h>
#import <time.h>

static const UInt32 hotKeyCode = kVK_ANSI_L;
static const UInt32 hotKeyModifiers = cmdKey | optionKey | controlKey;
static char logPath[PATH_MAX] = {0};

static void init_log_path(void) {
    uint32_t size = PATH_MAX;
    char executablePath[PATH_MAX] = {0};
    NSString *rootPath = [[NSFileManager defaultManager] currentDirectoryPath];

    if (_NSGetExecutablePath(executablePath, &size) == 0) {
        NSString *path = [[NSString stringWithUTF8String:executablePath] stringByStandardizingPath];
        NSRange appRange = [path rangeOfString:@".app/Contents/MacOS/" options:NSBackwardsSearch];

        if (appRange.location != NSNotFound) {
            NSString *appPath = [path substringToIndex:appRange.location + 4];
            rootPath = [appPath stringByDeletingLastPathComponent];
        } else {
            rootPath = [path stringByDeletingLastPathComponent];
        }
    }

    NSString *logsPath = [rootPath stringByAppendingPathComponent:@"logs"];

    [[NSFileManager defaultManager] createDirectoryAtPath:logsPath
                              withIntermediateDirectories:YES
                                               attributes:nil
                                                    error:nil];

    NSString *path = [logsPath stringByAppendingPathComponent:@"display-layout-toggle.log"];
    snprintf(logPath, sizeof(logPath), "%s", [path fileSystemRepresentation]);
}

static void log_message(const char *message) {
    if (logPath[0] == '\0') {
        init_log_path();
    }

    FILE *file = fopen(logPath, "a");
    if (!file) {
        return;
    }

    time_t now = time(NULL);
    struct tm tm_now;
    localtime_r(&now, &tm_now);

    char timestamp[64];
    strftime(timestamp, sizeof(timestamp), "%Y-%m-%dT%H:%M:%S%z", &tm_now);
    fprintf(file, "[%s] %s\n", timestamp, message);
    fclose(file);
}

static bool get_displays(CGDirectDisplayID *builtIn, CGDirectDisplayID *external) {
    uint32_t count = 0;
    CGGetActiveDisplayList(0, NULL, &count);
    if (count < 2) {
        log_message("Need at least two active displays.");
        return false;
    }

    CGDirectDisplayID displays[count];
    CGGetActiveDisplayList(count, displays, &count);

    *builtIn = 0;
    *external = 0;

    for (uint32_t i = 0; i < count; i++) {
        if (CGDisplayIsBuiltin(displays[i])) {
            *builtIn = displays[i];
        }
    }

    for (uint32_t i = 0; i < count; i++) {
        if (!CGDisplayIsBuiltin(displays[i]) && CGDisplayIsMain(displays[i])) {
            *external = displays[i];
            break;
        }
    }

    if (*external == 0) {
        for (uint32_t i = 0; i < count; i++) {
            if (!CGDisplayIsBuiltin(displays[i])) {
                *external = displays[i];
                break;
            }
        }
    }

    if (*builtIn == 0) {
        log_message("No built-in display found.");
        return false;
    }

    if (*external == 0) {
        log_message("No external display found.");
        return false;
    }

    return true;
}

static void toggle_display_layout(void) {
    CGDirectDisplayID builtIn;
    CGDirectDisplayID external;
    if (!get_displays(&builtIn, &external)) {
        return;
    }

    CGRect builtInBounds = CGDisplayBounds(builtIn);
    CGRect externalBounds = CGDisplayBounds(external);
    bool isCurrentlyRight = CGRectGetMinX(builtInBounds) >= CGRectGetMaxX(externalBounds) - 8;

    int32_t targetX = isCurrentlyRight ? 0 : (int32_t)llround(CGRectGetWidth(externalBounds));
    int32_t targetY = isCurrentlyRight ? (int32_t)llround(CGRectGetHeight(externalBounds)) : 0;

    CGDisplayConfigRef config = NULL;
    CGError beginError = CGBeginDisplayConfiguration(&config);
    if (beginError != kCGErrorSuccess || !config) {
        char message[160];
        snprintf(message, sizeof(message), "Failed to begin display configuration: %d", beginError);
        log_message(message);
        return;
    }

    CGConfigureDisplayOrigin(config, external, 0, 0);
    CGConfigureDisplayOrigin(config, builtIn, targetX, targetY);
    CGError completeError = CGCompleteDisplayConfiguration(config, kCGConfigurePermanently);

    char message[256];
    if (completeError == kCGErrorSuccess) {
        snprintf(
            message,
            sizeof(message),
            "Moved built-in display %s of external display. builtIn=%u external=%u origin=(%d,%d)",
            isCurrentlyRight ? "below" : "right",
            builtIn,
            external,
            targetX,
            targetY
        );
    } else {
        snprintf(message, sizeof(message), "Failed to complete display configuration: %d", completeError);
    }
    log_message(message);
}

static OSStatus hot_key_handler(EventHandlerCallRef nextHandler, EventRef event, void *userData) {
    (void)nextHandler;
    (void)userData;

    EventHotKeyID hotKeyID;
    GetEventParameter(
        event,
        kEventParamDirectObject,
        typeEventHotKeyID,
        NULL,
        sizeof(hotKeyID),
        NULL,
        &hotKeyID
    );

    if (hotKeyID.id == 1) {
        log_message("Hotkey received.");
        toggle_display_layout();
    }

    return noErr;
}

static CGEventRef keyboard_event_handler(
    CGEventTapProxy proxy,
    CGEventType type,
    CGEventRef event,
    void *userInfo
) {
    (void)proxy;
    (void)userInfo;

    if (type != kCGEventKeyDown) {
        return event;
    }

    int64_t keyCode = CGEventGetIntegerValueField(event, kCGKeyboardEventKeycode);
    CGEventFlags flags = CGEventGetFlags(event);
    bool hasCommand = (flags & kCGEventFlagMaskCommand) != 0;
    bool hasOption = (flags & kCGEventFlagMaskAlternate) != 0;
    bool hasControl = (flags & kCGEventFlagMaskControl) != 0;

    if (keyCode == hotKeyCode && hasCommand && hasOption && hasControl) {
        log_message("Keyboard event tap received hotkey.");
        toggle_display_layout();
        return NULL;
    }

    return event;
}

int main(int argc, char **argv) {
    @autoreleasepool {
        init_log_path();

        if (argc > 1 && strcmp(argv[1], "--toggle") == 0) {
            toggle_display_layout();
            return 0;
        }

        [NSApplication sharedApplication];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyAccessory];

        EventHotKeyID hotKeyID;
        hotKeyID.signature = 'DLTG';
        hotKeyID.id = 1;

        EventHotKeyRef hotKeyRef = NULL;
        OSStatus registerError = RegisterEventHotKey(
            hotKeyCode,
            hotKeyModifiers,
            hotKeyID,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef
        );

        if (registerError != noErr) {
            char message[160];
            snprintf(message, sizeof(message), "Failed to register hotkey Ctrl+Option+Command+L: %d", registerError);
            log_message(message);
            return 1;
        }

        EventTypeSpec eventType;
        eventType.eventClass = kEventClassKeyboard;
        eventType.eventKind = kEventHotKeyPressed;

        InstallApplicationEventHandler(
            NewEventHandlerUPP(hot_key_handler),
            1,
            &eventType,
            NULL,
            NULL
        );

        CGEventMask eventMask = CGEventMaskBit(kCGEventKeyDown);
        CFMachPortRef eventTap = CGEventTapCreate(
            kCGSessionEventTap,
            kCGHeadInsertEventTap,
            kCGEventTapOptionDefault,
            eventMask,
            keyboard_event_handler,
            NULL
        );

        if (eventTap) {
            CFRunLoopSourceRef source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, eventTap, 0);
            CFRunLoopAddSource(CFRunLoopGetCurrent(), source, kCFRunLoopCommonModes);
            CGEventTapEnable(eventTap, true);
            log_message("Keyboard event tap enabled.");
            CFRelease(source);
        } else {
            log_message("Failed to create keyboard event tap. Grant Accessibility/Input Monitoring permission if the hotkey does not work.");
        }

        log_message("DisplayLayoutToggle started as Cocoa accessory app. Hotkey: Ctrl+Option+Command+L");
        [NSApp run];
    }

    return 0;
}
