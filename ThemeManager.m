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
        return (self.designStyle == MICDesignStyleSkeuomorphic)
            ? [UIColor colorWithRed:0.11 green:0.13 blue:0.16 alpha:1.0]
            : [UIColor colorWithRed:0.09 green:0.09 blue:0.11 alpha:1.0];
    }
    return (self.designStyle == MICDesignStyleSkeuomorphic)
        ? [UIColor colorWithRed:0.83 green:0.86 blue:0.90 alpha:1.0]
        : [UIColor colorWithRed:0.95 green:0.95 blue:0.97 alpha:1.0];
}

- (UIColor *)cellBackgroundColor {
    if (self.betaDesignEnabled) {
        return self.colorTheme == MICColorThemeDark
            ? [UIColor colorWithRed:0.14 green:0.13 blue:0.17 alpha:1.0]
            : [UIColor colorWithRed:0.953 green:0.929 blue:0.969 alpha:1.0];
    }
    return (self.colorTheme == MICColorThemeDark)
        ? [UIColor colorWithRed:0.16 green:0.17 blue:0.20 alpha:1.0]
        : [UIColor whiteColor];
}

- (UIColor *)outlineColor {
    return (self.colorTheme == MICColorThemeDark)
        ? [UIColor colorWithRed:0.28 green:0.26 blue:0.32 alpha:1.0]
        : [UIColor colorWithRed:0.84 green:0.80 blue:0.88 alpha:1.0];
}

- (UIColor *)primaryContainerColor {
    return (self.colorTheme == MICColorThemeDark)
        ? [UIColor colorWithRed:0.31 green:0.22 blue:0.55 alpha:1.0]
        : [UIColor colorWithRed:0.918 green:0.867 blue:1.0 alpha:1.0];
}

- (UIColor *)onPrimaryContainerColor {
    return (self.colorTheme == MICColorThemeDark)
        ? [UIColor colorWithRed:0.918 green:0.867 blue:1.0 alpha:1.0]
        : [UIColor colorWithRed:0.13 green:0.0 blue:0.36 alpha:1.0];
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
    if (self.colorTheme == MICColorThemeDark) return [UIColor colorWithRed:0.35 green:0.68 blue:1.0 alpha:1.0];
    if (self.designStyle == MICDesignStyleSkeuomorphic) return [UIColor colorWithRed:0.18 green:0.36 blue:0.60 alpha:1.0];
    return [UIColor colorWithRed:0.0 green:0.48 blue:1.0 alpha:1.0];
}

+ (UIImage *)solidImageWithColor:(UIColor *)c {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(1, 1), YES, 0.0);
    [c setFill];
    UIRectFill(CGRectMake(0, 0, 1, 1));
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return img;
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

    if (self.betaDesignEnabled) {
        UIColor *bgCol = dark ? [UIColor colorWithRed:0.13 green:0.12 blue:0.15 alpha:1.0] : [UIColor colorWithRed:0.953 green:0.929 blue:0.969 alpha:1.0];
        [bar setBackgroundImage:[ThemeManager solidImageWithColor:bgCol] forBarMetrics:UIBarMetricsDefault];
        if ([bar respondsToSelector:@selector(setShadowImage:)]) bar.shadowImage = [[UIImage alloc] init];
        bar.tintColor = [self accentColor];
        bar.titleTextAttributes = @{NSForegroundColorAttributeName: [self textColor]};
    } else if (skeuo) {
        UIColor *top = dark ? [UIColor colorWithRed:0.22 green:0.24 blue:0.28 alpha:1.0] : [UIColor colorWithRed:0.45 green:0.56 blue:0.71 alpha:1.0];
        UIColor *bot = dark ? [UIColor colorWithRed:0.09 green:0.10 blue:0.13 alpha:1.0] : [UIColor colorWithRed:0.21 green:0.33 blue:0.51 alpha:1.0];
        [bar setBackgroundImage:[ThemeManager gradientImageWithTop:top bottom:bot height:44] forBarMetrics:UIBarMetricsDefault];
        bar.tintColor = [UIColor whiteColor];
        bar.titleTextAttributes = @{NSForegroundColorAttributeName: [UIColor whiteColor]};
    } else {
        [bar setBackgroundImage:nil forBarMetrics:UIBarMetricsDefault];
        if ([bar respondsToSelector:@selector(setBarTintColor:)]) {
            bar.barTintColor = dark ? [UIColor colorWithRed:0.12 green:0.12 blue:0.14 alpha:1.0] : [UIColor whiteColor];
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
        tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    } else {
        tableView.separatorStyle = UITableViewCellSeparatorStyleSingleLine;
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

    if (self.betaDesignEnabled) {
        UIColor *bgCol = dark ? [UIColor colorWithRed:0.13 green:0.12 blue:0.15 alpha:1.0] : [UIColor colorWithRed:0.953 green:0.929 blue:0.969 alpha:1.0];
        tab.tabBar.backgroundImage = [ThemeManager solidImageWithColor:bgCol];
        tab.tabBar.tintColor = [self accentColor];
    } else if (skeuo) {
        tab.tabBar.backgroundImage = [ThemeManager gradientImageWithTop:[UIColor colorWithWhite:0.20 alpha:1.0] bottom:[UIColor colorWithWhite:0.05 alpha:1.0] height:49];
        tab.tabBar.tintColor = [UIColor colorWithRed:0.35 green:0.72 blue:1.0 alpha:1.0];
    } else {
        tab.tabBar.backgroundImage = nil;
        if ([tab.tabBar respondsToSelector:@selector(setBarTintColor:)]) {
            tab.tabBar.barTintColor = dark ? [UIColor colorWithRed:0.12 green:0.12 blue:0.14 alpha:1.0] : [UIColor whiteColor];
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

- (void)styleSegmentedControl:(UISegmentedControl *)seg {
    if (self.betaDesignEnabled) {
        seg.tintColor = [self accentColor];
        [seg setTitleTextAttributes:@{NSForegroundColorAttributeName: [self textColor], NSFontAttributeName: [UIFont systemFontOfSize:13]} forState:UIControlStateNormal];
        [seg setTitleTextAttributes:@{NSForegroundColorAttributeName: [self onPrimaryContainerColor], NSFontAttributeName: [UIFont boldSystemFontOfSize:13]} forState:UIControlStateSelected];
    } else {
        BOOL darkOrSkeuo = (self.colorTheme == MICColorThemeDark || self.designStyle == MICDesignStyleSkeuomorphic);
        seg.tintColor = darkOrSkeuo ? [UIColor whiteColor] : [self accentColor];
        UIColor *norm = darkOrSkeuo ? [UIColor whiteColor] : [self accentColor];
        UIColor *sel = darkOrSkeuo ? [UIColor blackColor] : [UIColor whiteColor];
        [seg setTitleTextAttributes:@{NSForegroundColorAttributeName: norm, NSFontAttributeName: [UIFont systemFontOfSize:13]} forState:UIControlStateNormal];
        [seg setTitleTextAttributes:@{NSForegroundColorAttributeName: sel, NSFontAttributeName: [UIFont boldSystemFontOfSize:13]} forState:UIControlStateSelected];
    }
}

- (UIButton *)makeFABWithTitle:(NSString *)title target:(id)target action:(SEL)action {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
    btn.frame = CGRectMake(0, 0, 56, 56);
    btn.layer.cornerRadius = 16.0;
    btn.layer.shadowColor = [UIColor blackColor].CGColor;
    btn.layer.shadowOpacity = 0.28;
    btn.layer.shadowOffset = CGSizeMake(0, 4);
    btn.layer.shadowRadius = 6.0;
    btn.backgroundColor = [self primaryContainerColor];
    [btn setTitleColor:[self onPrimaryContainerColor] forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont boldSystemFontOfSize:24];
    [btn setTitle:title forState:UIControlStateNormal];
    [btn addTarget:target action:action forControlEvents:UIControlEventTouchUpInside];
    return btn;
}

- (void)layoutFAB:(UIButton *)fab inTableView:(UITableView *)tv {
    if (!fab) return;
    fab.hidden = !self.betaDesignEnabled;
    if (!self.betaDesignEnabled) return;
    fab.backgroundColor = [self primaryContainerColor];
    [fab setTitleColor:[self onPrimaryContainerColor] forState:UIControlStateNormal];
    CGFloat bottomInset = tv.contentInset.bottom;
    if ([tv respondsToSelector:@selector(adjustedContentInset)]) {
        UIEdgeInsets ins = UIEdgeInsetsZero;
        NSMethodSignature *sig = [tv methodSignatureForSelector:@selector(adjustedContentInset)];
        NSInvocation *inv = [NSInvocation invocationWithMethodSignature:sig];
        [inv setSelector:@selector(adjustedContentInset)]; [inv setTarget:tv]; [inv invoke]; [inv getReturnValue:&ins];
        bottomInset = ins.bottom;
    }
    CGFloat x = tv.bounds.size.width - 72.0;
    CGFloat y = tv.contentOffset.y + tv.bounds.size.height - bottomInset - 72.0;
    fab.frame = CGRectMake(x, y, 56.0, 56.0);
    [tv bringSubviewToFront:fab];
}

- (UIView *)prepareMD3CardInCell:(UITableViewCell *)cell {
    UIView *card = [cell.contentView viewWithTag:9001];
    if (!self.betaDesignEnabled) {
        if (card) [card removeFromSuperview];
        cell.backgroundColor = [self cellBackgroundColor];
        cell.contentView.backgroundColor = [UIColor clearColor];
        return nil;
    }
    cell.backgroundColor = [UIColor clearColor];
    cell.contentView.backgroundColor = [UIColor clearColor];
    if (!card) {
        card = [[UIView alloc] initWithFrame:CGRectInset(cell.contentView.bounds, 10, 4)];
        card.tag = 9001;
        card.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        card.layer.cornerRadius = 16.0;
        card.layer.borderWidth = 1.0;
        [cell.contentView insertSubview:card atIndex:0];
    }
    card.frame = CGRectInset(cell.contentView.bounds, 10, 4);
    card.backgroundColor = [self cellBackgroundColor];
    card.layer.borderColor = [self outlineColor].CGColor;
    return card;
}

@end