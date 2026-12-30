#import <UIKit/UIKit.h>

extern NSString *const MICThemeDidChangeNotification;

typedef NS_ENUM(NSInteger, MICDesignStyle) {
    MICDesignStyleModern = 0,
    MICDesignStyleSkeuomorphic = 1,
    MICDesignStyleMD3 = 2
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
- (UIColor *)outlineColor;
- (UIColor *)primaryContainerColor;
- (UIColor *)onPrimaryContainerColor;
- (UIColor *)textColor;
- (UIColor *)secondaryTextColor;
- (UIColor *)accentColor;

- (void)applyToWindow:(UIWindow *)window;
- (void)applyToTableView:(UITableView *)tableView;
- (void)applyToNavigationController:(UINavigationController *)nav;
- (void)styleSegmentedControl:(UISegmentedControl *)seg;
- (UIButton *)makeFABWithImage:(UIImage *)image target:(id)target action:(SEL)action;
- (UIButton *)makeFABWithTitle:(NSString *)title target:(id)target action:(SEL)action;
- (void)layoutFAB:(UIButton *)fab inTableView:(UITableView *)tv;
- (UIView *)prepareMD3CardInCell:(UITableViewCell *)cell;
- (void)configureMD3Cell:(UITableViewCell *)cell title:(NSString *)title subtitle:(NSString *)subtitle badge:(NSString *)badge;
- (UIView *)makeMD3ChipsHeader:(NSArray *)titles selectedIndex:(NSInteger)selIdx width:(CGFloat)w target:(id)target action:(SEL)action;

@end