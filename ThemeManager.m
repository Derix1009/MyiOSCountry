#import "ThemeManager.h"

NSString *const MICThemeDidChangeNotification = @"MICThemeDidChangeNotification";
static NSString *const kPrefStyle = @"mic_design_style";
static NSString *const kPrefTheme = @"mic_color_theme";
static NSString *const kPrefBetaUnlocked = @"mic_beta_unlocked";
static NSString *const kPrefBetaEnabled = @"mic_beta_enabled";

@implementation ThemeManager

+ (instancetype)shared {
    static ThemeManager *inst = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ inst = [[ThemeManager alloc] init]; });
    return inst;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        NSUserDefaults *ud = [NSUserDefaults standardUserDefaults];
        _designStyle = [ud integerForKey:kPrefStyle];
        _colorTheme = [ud integerForKey:kPrefTheme];
        _betaUnlocked = [ud boolForKey:kPrefBetaUnlocked];
        _betaDesignEnabled = [ud boolForKey:kPrefBetaEnabled];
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

- (void)setBetaUnlocked:(BOOL)betaUnlocked {
    _betaUnlocked = betaUnlocked;
    [[NSUserDefaults standardUserDefaults] setBool:betaUnlocked forKey:kPrefBetaUnlocked];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)setBetaDesignEnabled:(BOOL)betaDesignEnabled {
    _betaDesignEnabled = betaDesignEnabled;
    [[NSUserDefaults standardUserDefaults] setBool:betaDesignEnabled forKey:kPrefBetaEnabled];
    [[NSUserDefaults standardUserDefaults] synchronize];
    [[NSNotificationCenter defaultCenter] postNotificationName:MICThemeDidChangeNotification object:nil];
}

- (UIColor *)backgroundColor {
    if (self.betaDesignEnabled) {
        return self.colorTheme == MICColorThemeDark
            ? [UIColor colorWithRed:0.08 green:0.07 blue:0.09 alpha:1.0]
            : [UIColor colorWithRed:0.996 green:0.969 blue:1.0 alpha:1.0];
    }
    if (self.colorTheme == MICColorThemeDark) {
        if (self.designStyle == MICDesignStyleSkeuomorphic) {
            return [UIColor colorWithRed:0.11 green:0.13 blue:0.16 alpha:1.0];
        }
        return [UIColor colorWithRed:0.09 green:0.09 blue:0.11 alpha:1.0];
    }
    if (self.designStyle == MICDesignStyleSkeuomorphic) {
        return [UIColor colorWithRed:0.83 green:0.86 blue:0.90 alpha:1.0];
    }
    return [UIColor colorWithRed:0.95 green:0.95 blue:0.97 alpha:1.0];
}

- (UIColor *)cellBackgroundColor {
    if (self.betaDesignEnabled) {
        return self.colorTheme == MICColorThemeDark
            ? [UIColor colorWithRed:0.13 green:0.12 blue:0.15 alpha:1.0]
            : [UIColor colorWithRed:0.953 green:0.929 blue:0.969 alpha:1.0];
    }
    if (self.colorTheme == MICColorThemeDark) {
        return [UIColor colorWithRed:0.16 green:0.17 blue:0.20 alpha:1.0];
    }
    return [UIColor whiteColor];
}

- (UIColor *)textColor {
    if (self.betaDesignEnabled) {
        return self.colorTheme == MICColorThemeDark
            ? [UIColor colorWithRed:0.90 green:0.88 blue:0.91 alpha:1.0]
            : [UIColor colorWithRed:0.11 green:0.11 blue:0.13 alpha:1.0];
    }
    return self.colorTheme == MICColorThemeDark ? [UIColor colorWithWhite:0.96 alpha:1.0] : [UIColor blackColor];
}

- (UIColor *)secondaryTextColor {
    if (self.betaDesignEnabled) {
        return self.colorTheme == MICColorThemeDark
            ? [UIColor colorWithRed:0.79 green:0.77 blue:0.82 alpha:1.0]
            : [UIColor colorWithRed:0.29 green:0.27 blue:0.31 alpha:1.0];
    }
    return self.colorTheme == MICColorThemeDark ? [UIColor colorWithWhite:0.65 alpha:1.0] : [UIColor darkGrayColor];
}

- (UIColor *)accentColor {
    if (self.betaDesignEnabled) {
        return self.colorTheme == MICColorThemeDark
            ? [UIColor colorWithRed:0.816 green:0.737 blue:1.0 alpha:1.0]
            : [UIColor colorWithRed:0.404 green:0.314 blue:0.643 alpha:1.0];
    }
    if (self.colorTheme == MICColorThemeDark) {
        return [UIColor colorWithRed:0.35 green:0.68 blue:1.0 alpha:1.0];
    }
    if (self.designStyle == MICDesignStyleSkeuomorphic) {
        return [UIColor colorWithRed:0.18 green:0.36 blue:0.60 alpha:1.0];
    }
    return [UIColor colorWithRed:0.0 green:0.48 blue:1.0 alpha:1.0];
}

+ (UIImage *)gradientImageWithTop:(UIColor *)top bottom:(UIColor *)bottom height:(CGFloat)h {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(1, h), YES, 0.0);
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGColorSpaceRef cs = CGColorSpaceCreateDeviceRGB();
    NSArray *colors = @[(id)top.CGColor, (id)bottom.CGColor];
    CGGradientRef grad = CGGradientCreateWithColors(cs, (__bridge CFArrayRef)colors, NULL);
    CGContextDrawLinearGradient(ctx, grad, CGPointMake(0, 0), CGPointMake(0, h), 0);
    CGGradientRelease(grad);
    CGColorSpaceRelease(cs);
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return [img resizableImageWithCapInsets:UIEdgeInsetsZero];
}

- (void)applyToNavigationController:(UINavigationController *)nav {
    UINavigationBar *bar = nav.navigationBar;
    BOOL dark = (self.colorTheme == MICColorThemeDark);
    BOOL skeuo = (self.designStyle == MICDesignStyleSkeuomorphic) && !self.betaDesignEnabled;

    if (skeuo) {
        UIColor *top = dark ? [UIColor colorWithRed:0.22 green:0.24 blue:0.28 alpha:1.0] : [UIColor colorWithRed:0.45 green:0.56 blue:0.71 alpha:1.0];
        UIColor *bot = dark ? [UIColor colorWithRed:0.09 green:0.10 blue:0.13 alpha:1.0] : [UIColor colorWithRed:0.21 green:0.33 blue:0.51 alpha:1.0];
        [bar setBackgroundImage:[ThemeManager gradientImageWithTop:top bottom:bot height:44] forBarMetrics:UIBarMetricsDefault];
        bar.tintColor = [UIColor whiteColor];
        bar.titleTextAttributes = @{NSForegroundColorAttributeName: [UIColor whiteColor]};
    } else {
        [bar setBackgroundImage:nil forBarMetrics:UIBarMetricsDefault];
        if ([bar respondsToSelector:@selector(setBarTintColor:)]) {
            if (self.betaDesignEnabled) {
                bar.barTintColor = dark ? [UIColor colorWithRed:0.13 green:0.12 blue:0.15 alpha:1.0] : [UIColor colorWithRed:0.953 green:0.929 blue:0.969 alpha:1.0];
            } else {
                bar.barTintColor = dark ? [UIColor colorWithRed:0.12 green:0.12 blue:0.14 alpha:1.0] : [UIColor whiteColor];
            }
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
    if (self.betaDesignEnabled) {
        tableView.separatorColor = (self.colorTheme == MICColorThemeDark)
            ? [UIColor colorWithRed:0.29 green:0.27 blue:0.33 alpha:1.0]
            : [UIColor colorWithRed:0.80 green:0.77 blue:0.84 alpha:1.0];
    } else {
        tableView.separatorColor = (self.colorTheme == MICColorThemeDark) ? [UIColor colorWithWhite:0.26 alpha:1.0] : [UIColor colorWithWhite:0.82 alpha:1.0];
    }
    [tableView reloadData];
}

- (void)applyToWindow:(UIWindow *)window {
    window.backgroundColor = [self backgroundColor];
    if (![window.rootViewController isKindOfClass:[UITabBarController class]]) return;
    UITabBarController *tab = (UITabBarController *)window.rootViewController;
    BOOL dark = (self.colorTheme == MICColorThemeDark);
    BOOL skeuo = (self.designStyle == MICDesignStyleSkeuomorphic) && !self.betaDesignEnabled;

    if (skeuo) {
        tab.tabBar.backgroundImage = [ThemeManager gradientImageWithTop:[UIColor colorWithWhite:0.20 alpha:1.0] bottom:[UIColor colorWithWhite:0.05 alpha:1.0] height:49];
        tab.tabBar.tintColor = [UIColor colorWithRed:0.35 green:0.72 blue:1.0 alpha:1.0];
    } else {
        tab.tabBar.backgroundImage = nil;
        if ([tab.tabBar respondsToSelector:@selector(setBarTintColor:)]) {
            if (self.betaDesignEnabled) {
                tab.tabBar.barTintColor = dark ? [UIColor colorWithRed:0.13 green:0.12 blue:0.15 alpha:1.0] : [UIColor colorWithRed:0.953 green:0.929 blue:0.969 alpha:1.0];
            } else {
                tab.tabBar.barTintColor = dark ? [UIColor colorWithRed:0.12 green:0.12 blue:0.14 alpha:1.0] : [UIColor whiteColor];
            }
            tab.tabBar.tintColor = [self accentColor];
        } else {
            tab.tabBar.tintColor = dark ? [UIColor blackColor] : nil;
        }
    }

    for (UIViewController *vc in tab.viewControllers) {
        if ([vc isKindOfClass:[UINavigationController class]]) {
            [self applyToNavigationController:(UINavigationController *)vc];
        }
    }
}

@end