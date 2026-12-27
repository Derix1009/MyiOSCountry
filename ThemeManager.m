#import "ThemeManager.h"

NSString *const MICThemeDidChangeNotification = @"MICThemeDidChangeNotification";
static NSString *const kPrefStyle = @"mic_design_style";
static NSString *const kPrefTheme = @"mic_color_theme";

@implementation ThemeManager

+ (instancetype)shared {
    static ThemeManager *inst = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        inst = [[ThemeManager alloc] init];
    });
    return inst;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
        _designStyle = [ud integerForKey:kPrefStyle];
        _colorTheme = [ud integerForKey:kPrefTheme];
    }
    return self;
}

- (void)setDesignStyle:(MICDesignStyle)designStyle {
    _designStyle = designStyle;
    [[NSUserDefaults standardUserDefaults] setInteger:designStyle forKey:kPrefStyle];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:MICThemeDidChangeNotification object:nil];
}

- (void)setColorTheme:(MICColorTheme)colorTheme {
    _colorTheme = colorTheme;
    [[NSUserDefaults standardUserDefaults] setInteger:colorTheme forKey:kPrefTheme];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:MICThemeDidChangeNotification object:nil];
}

- (UIColor *)backgroundColor {
    if (self.colorTheme == MICColorThemeDark) {
        return [UIColor colorWithRed:0.10 green:0.10 blue:0.12 alpha:1.0];
    }
    if (self.designStyle == MICDesignStyleSkeuomorphic) {
        return [UIColor colorWithRed:0.85 green:0.87 blue:0.90 alpha:1.0];
    }
    return [UIColor colorWithRed:0.95 green:0.95 blue:0.97 alpha:1.0];
}

- (UIColor *)cellBackgroundColor {
    if (self.colorTheme == MICColorThemeDark) {
        return [UIColor colorWithRed:0.16 green:0.16 blue:0.18 alpha:1.0];
    }
    return [UIColor whiteColor];
}

- (UIColor *)textColor {
    return self.colorTheme == MICColorThemeDark ? [UIColor whiteColor] : [UIColor blackColor];
}

- (UIColor *)secondaryTextColor {
    return self.colorTheme == MICColorThemeDark ? [UIColor lightGrayColor] : [UIColor darkGrayColor];
}

- (UIColor *)accentColor {
    if (self.designStyle == MICDesignStyleSkeuomorphic) {
        return [UIColor colorWithRed:0.18 green:0.36 blue:0.60 alpha:1.0];
    }
    return [UIColor colorWithRed:0.0 green:0.48 blue:1.0 alpha:1.0];
}

- (void)applyToNavigationController:(UINavigationController *)nav {
    UINavigationBar *bar = nav.navigationBar;
    BOOL dark = (self.colorTheme == MICColorThemeDark);
    BOOL skeuo = (self.designStyle == MICDesignStyleSkeuomorphic);

    if (skeuo) {
        UIColor *classicBlue = dark ? [UIColor colorWithRed:0.12 green:0.15 blue:0.22 alpha:1.0] : [UIColor colorWithRed:0.22 green:0.35 blue:0.55 alpha:1.0];
        if ([bar respondsToSelector:@selector(setBarTintColor:)]) {
            bar.barTintColor = classicBlue;
            bar.tintColor = [UIColor whiteColor];
        } else {
            bar.tintColor = classicBlue;
        }
        bar.titleTextAttributes = @{NSForegroundColorAttributeName: [UIColor whiteColor]};
    } else {
        if ([bar respondsToSelector:@selector(setBarTintColor:)]) {
            bar.barTintColor = dark ? [UIColor colorWithRed:0.13 green:0.13 blue:0.15 alpha:1.0] : [UIColor whiteColor];
            bar.tintColor = [self accentColor];
        } else {
            bar.tintColor = dark ? [UIColor darkGrayColor] : nil;
        }
        bar.titleTextAttributes = @{NSForegroundColorAttributeName: [self textColor]};
    }
}

- (void)applyToTableView:(UITableView *)tableView {
    tableView.backgroundColor = [self backgroundColor];
    tableView.backgroundView = nil;
    tableView.separatorColor = (self.colorTheme == MICColorThemeDark) ? [UIColor colorWithWhite:0.28 alpha:1.0] : [UIColor colorWithWhite:0.82 alpha:1.0];
    [tableView reloadData];
}

- (void)applyToWindow:(UIWindow *)window {
    if (![window.rootViewController isKindOfClass:[UITabBarController class]]) return;
    UITabBarController *tab = (UITabBarController *)window.rootViewController;
    BOOL dark = (self.colorTheme == MICColorThemeDark);
    BOOL skeuo = (self.designStyle == MICDesignStyleSkeuomorphic);

    if ([tab.tabBar respondsToSelector:@selector(setBarTintColor:)]) {
        if (skeuo) {
            tab.tabBar.barTintColor = [UIColor colorWithRed:0.12 green:0.12 blue:0.14 alpha:1.0];
            tab.tabBar.tintColor = [UIColor colorWithRed:0.35 green:0.70 blue:1.0 alpha:1.0];
        } else {
            tab.tabBar.barTintColor = dark ? [UIColor colorWithRed:0.13 green:0.13 blue:0.15 alpha:1.0] : [UIColor whiteColor];
            tab.tabBar.tintColor = [self accentColor];
        }
    } else {
        tab.tabBar.tintColor = dark || skeuo ? [UIColor blackColor] : nil;
    }

    for (UIViewController *vc in tab.viewControllers) {
        if ([vc isKindOfClass:[UINavigationController class]]) {
            [self applyToNavigationController:(UINavigationController *)vc];
        }
    }
}

@end