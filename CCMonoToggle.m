#import "CCMonoToggle.h"

#import <dlfcn.h>
#import <dispatch/dispatch.h>

typedef BOOL (*CCMonoAudioGetter)(void);
typedef void (*CCMonoAudioSetter)(int);

static CCMonoAudioGetter getMonoAudioEnabledFn;
static CCMonoAudioSetter setMonoAudioEnabledFn;

static void CCMonoLoadAccessibilityFunctions(void) {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        // libAccessibility is already loaded in SpringBoard; fall back to dlopen.
        getMonoAudioEnabledFn = (CCMonoAudioGetter)dlsym(RTLD_DEFAULT, "_AXSMonoAudioEnabled");
        setMonoAudioEnabledFn = (CCMonoAudioSetter)dlsym(RTLD_DEFAULT, "_AXSMonoAudioSetEnabled");
        if (!getMonoAudioEnabledFn || !setMonoAudioEnabledFn) {
            void *handle = dlopen("/usr/lib/libAccessibility.dylib", RTLD_LAZY);
            if (handle) {
                if (!getMonoAudioEnabledFn) {
                    getMonoAudioEnabledFn = (CCMonoAudioGetter)dlsym(handle, "_AXSMonoAudioEnabled");
                }
                if (!setMonoAudioEnabledFn) {
                    setMonoAudioEnabledFn = (CCMonoAudioSetter)dlsym(handle, "_AXSMonoAudioSetEnabled");
                }
                // Intentionally never dlclose: the cached function pointers stay valid.
            }
        }
    });
}

static BOOL CCMonoAudioIsEnabled(void) {
    CCMonoLoadAccessibilityFunctions();
    if (getMonoAudioEnabledFn) {
        return getMonoAudioEnabledFn();
    }
    // Fallback: same preference the getter reads.
    CFPropertyListRef value = CFPreferencesCopyAppValue(CFSTR("MonoAudioEnabled"), CFSTR("com.apple.Accessibility"));
    BOOL enabled = value ? CFBooleanGetValue((CFBooleanRef)value) : NO;
    if (value) {
        CFRelease(value);
    }
    return enabled;
}

static void CCMonoAudioSetEnabled(BOOL enabled) {
    CCMonoLoadAccessibilityFunctions();
    if (setMonoAudioEnabledFn) {
        setMonoAudioEnabledFn(enabled ? 1 : 0);
        return;
    }
    // Fallback matching what _AXSMonoAudioSetEnabled does internally.
    CFPreferencesSetAppValue(CFSTR("MonoAudioEnabled"), enabled ? kCFBooleanTrue : kCFBooleanFalse, CFSTR("com.apple.Accessibility"));
    CFPreferencesAppSynchronize(CFSTR("com.apple.Accessibility"));
    CFNotificationCenterPostNotification(CFNotificationCenterGetDarwinNotifyCenter(), CFSTR("com.apple.accessibility.monoaudio.status"), NULL, NULL, true);
}

static void CCMonoDarwinCallback(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    CCMonoToggle *toggle = (__bridge CCMonoToggle *)observer;
    dispatch_async(dispatch_get_main_queue(), ^{
        [toggle refreshState];
    });
}

@implementation CCMonoToggle

- (instancetype)init {
    if ((self = [super init])) {
        CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(), (__bridge void *)self, CCMonoDarwinCallback, CFSTR("com.apple.accessibility.monoaudio.status"), NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(refreshState) name:@"UIAccessibilityMonoAudioStatusDidChangeNotification" object:nil];
    }
    return self;
}

- (void)dealloc {
    CFNotificationCenterRemoveObserver(CFNotificationCenterGetDarwinNotifyCenter(), (__bridge void *)self, CFSTR("com.apple.accessibility.monoaudio.status"), NULL);
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (UIImage *)iconGlyph {
    UIImageSymbolConfiguration *configuration = [UIImageSymbolConfiguration configurationWithPointSize:22 weight:UIImageSymbolWeightMedium];
    UIImage *image = [UIImage systemImageNamed:@"hifispeaker" withConfiguration:configuration];
    return [image imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
}

- (UIColor *)selectedColor {
    return [UIColor systemBlueColor];
}

- (BOOL)isSelected {
    return CCMonoAudioIsEnabled();
}

- (void)setSelected:(BOOL)selected {
    CCMonoAudioSetEnabled(selected);
    [super refreshState];
}

@end
