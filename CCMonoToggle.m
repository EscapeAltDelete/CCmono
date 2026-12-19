#import <UIKit/UIKit.h>
#import <ControlCenterUIKit/CCUIToggleModule.h>

extern void _AXSMonoAudioSetEnabled(int enabled);

@interface CCMonoToggle : CCUIToggleModule
@end

@implementation CCMonoToggle

- (instancetype)init {
    self = [super init];
    if (self) {
        [NSNotificationCenter.defaultCenter addObserver:self
                                              selector:@selector(monoAudioChanged:)
                                                  name:UIAccessibilityMonoAudioStatusDidChangeNotification
                                                object:nil];
    }
    return self;
}

- (void)monoAudioChanged:(NSNotification *)notification {
    dispatch_async(dispatch_get_main_queue(), ^{
        [self refreshState];
    });
}

- (BOOL)isSelected {
    return UIAccessibilityIsMonoAudioEnabled();
}

- (void)setSelected:(BOOL)selected {
    _AXSMonoAudioSetEnabled(selected);
    [super refreshState];
}

- (UIImage *)iconGlyph {
    return [UIImage systemImageNamed:@"hifispeaker"];
}

- (UIColor *)selectedColor {
    return UIColor.systemBlueColor;
}

@end
