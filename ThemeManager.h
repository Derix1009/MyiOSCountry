#import <UIKit/UIKit.h>

extern NSString *const MICThemeDidChangeNotification;

typedef NS_ENUM(NSInteger, MICDesignStyle) {
    MICDesignStyleModern = 0,
    MICDesignStyleSkeuomorphic = 1
};

typedef NS_ENUM(NSInteger, MICColorTheme) {
    MICColorThemeLight = 0,
    MICColorThemeDark = 1
};

@interface ThemeManager : NSObject

+ (instancetype)shared;

@property (assign, nonatomic) MICDesignStyle designStyle;
@property (assign, nonatomic) MICColorTheme colorTheme;
@property (assign, nonatomic) BOOL betaUnlocked;
@property (assign, nonatomic) BOOL betaDesignEnabled;

- (UIColor *)backgroundColor;
- (UIColor *)cellBackgroundColor;
- (UIColor *)textColor;
- (UIColor *)secondaryTextColor;
- (UIColor *)accentColor;

- (void)applyToWindow:(UIWindow *)window;
- (void)applyToTableView:(UITableView *)tableView;
- (void)applyToNavigationController:(UINavigationController *)nav;

@end