#import "AppDelegate.h"
#import "FeedViewController.h"
#import "BoardsViewController.h"
#import "DialogsViewController.h"
#import "SocialViewController.h"
#import "ProfileViewController.h"
#import "MICIcons.h"
#import "ThemeManager.h"
#import "ApiService.h"
#import <objc/message.h>

@interface MICNavController : UINavigationController <UINavigationControllerDelegate>
@property (strong, nonatomic) UIView *md3Bar;
@property (strong, nonatomic) UIView *md3Line;
@property (strong, nonatomic) UILabel *md3TitleLabel;
@property (strong, nonatomic) UIButton *md3BackBtn;
@property (strong, nonatomic) NSMutableArray *md3RightBtns;
- (void)refreshMD3Bar;
@end

@implementation MICNavController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.delegate = self;
    self.md3RightBtns = [NSMutableArray array];

    self.md3Bar = [[UIView alloc] initWithFrame:CGRectZero];
    self.md3Line = [[UIView alloc] initWithFrame:CGRectZero];
    [self.md3Bar addSubview:self.md3Line];

    self.md3BackBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.md3BackBtn addTarget:self action:@selector(md3BackTap) forControlEvents:UIControlEventTouchUpInside];
    [self.md3Bar addSubview:self.md3BackBtn];

    self.md3TitleLabel = [[UILabel alloc] initWithFrame:CGRectZero];
    self.md3TitleLabel.font = [UIFont boldSystemFontOfSize:20];
    self.md3TitleLabel.backgroundColor = [UIColor clearColor];
    [self.md3Bar addSubview:self.md3TitleLabel];

    [self.view addSubview:self.md3Bar];
}

- (void)md3BackTap { [self popViewControllerAnimated:YES]; }

- (void)navigationController:(UINavigationController *)navigationController willShowViewController:(UIViewController *)viewController animated:(BOOL)animated {
    if ([ThemeManager shared].betaDesignEnabled) {
        if ([viewController respondsToSelector:@selector(setAutomaticallyAdjustsScrollViewInsets:)]) {
            viewController.automaticallyAdjustsScrollViewInsets = NO;
        }
        if ([viewController isKindOfClass:[UITableViewController class]]) {
            UITableView *tv = ((UITableViewController *)viewController).tableView;
            tv.contentInset = UIEdgeInsetsMake(6, 0, 16, 0);
            tv.scrollIndicatorInsets = UIEdgeInsetsZero;
        }
    }
    [self refreshMD3Bar];
}

- (UIImage *)iconForBarItem:(UIBarButtonItem *)item color:(UIColor *)color {
    NSString *sel = NSStringFromSelector(item.action);
    UIImage *base = nil;
    if ([sel rangeOfString:@"search"].location != NSNotFound) base = [MICIcons searchIcon];
    else if ([sel rangeOfString:@"load"].location != NSNotFound || [sel rangeOfString:@"reload"].location != NSNotFound) base = [MICIcons refreshIcon];
    else if ([sel rangeOfString:@"new"].location != NSNotFound || [sel rangeOfString:@"add"].location != NSNotFound) base = [MICIcons addIcon];
    else if ([sel rangeOfString:@"share"].location != NSNotFound || [sel rangeOfString:@"Menu"].location != NSNotFound) base = [MICIcons shareIcon];
    else if ([sel rangeOfString:@"send"].location != NSNotFound || [sel rangeOfString:@"reply"].location != NSNotFound || [sel rangeOfString:@"comment"].location != NSNotFound) base = [MICIcons editIcon];
    return base ? [MICIcons tintImage:base withColor:color] : nil;
}

- (void)refreshMD3Bar {
    ThemeManager *tm = [ThemeManager shared];
    BOOL md3 = tm.betaDesignEnabled;
    if (self.navigationBarHidden != md3) [self setNavigationBarHidden:md3 animated:NO];
    self.md3Bar.hidden = !md3;
    if (!md3) return;

    [self.view bringSubviewToFront:self.md3Bar];
    self.md3Bar.backgroundColor = [tm cellBackgroundColor];
    self.md3Line.backgroundColor = [tm outlineColor];
    self.md3TitleLabel.textColor = [tm textColor];
    [self.md3BackBtn setImage:[MICIcons tintImage:[MICIcons backIcon] withColor:[tm textColor]] forState:UIControlStateNormal];

    UIViewController *topVC = self.topViewController;
    self.md3TitleLabel.text = topVC.title ?: @"MyiOSCountry";
    self.md3BackBtn.hidden = (self.viewControllers.count <= 1);

    for (UIView *v in self.md3RightBtns) [v removeFromSuperview];
    [self.md3RightBtns removeAllObjects];

    NSMutableArray *allItems = [NSMutableArray array];
    if (topVC.navigationItem.rightBarButtonItems.count > 0) [allItems addObjectsFromArray:topVC.navigationItem.rightBarButtonItems];
    else if (topVC.navigationItem.rightBarButtonItem) [allItems addObject:topVC.navigationItem.rightBarButtonItem];
    if (topVC.navigationItem.leftBarButtonItem && self.viewControllers.count <= 1) [allItems addObject:topVC.navigationItem.leftBarButtonItem];

    for (NSInteger i = 0; i < (NSInteger)allItems.count; i++) {
        UIBarButtonItem *item = allItems[i];
        UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
        b.tag = i;
        UIImage *ico = [self iconForBarItem:item color:[tm accentColor]];
        if (ico) {
            [b setImage:ico forState:UIControlStateNormal];
        } else {
            b.titleLabel.font = [UIFont boldSystemFontOfSize:14];
            [b setTitleColor:[tm accentColor] forState:UIControlStateNormal];
            [b setTitle:(item.title ?: @"•••") forState:UIControlStateNormal];
        }
        [b addTarget:self action:@selector(md3RightTap:) forControlEvents:UIControlEventTouchUpInside];
        [self.md3Bar addSubview:b];
        [self.md3RightBtns addObject:b];
    }
    [self.view setNeedsLayout];
}

- (void)md3RightTap:(UIButton *)sender {
    UIViewController *topVC = self.topViewController;
    NSMutableArray *allItems = [NSMutableArray array];
    if (topVC.navigationItem.rightBarButtonItems.count > 0) [allItems addObjectsFromArray:topVC.navigationItem.rightBarButtonItems];
    else if (topVC.navigationItem.rightBarButtonItem) [allItems addObject:topVC.navigationItem.rightBarButtonItem];
    if (topVC.navigationItem.leftBarButtonItem && self.viewControllers.count <= 1) [allItems addObject:topVC.navigationItem.leftBarButtonItem];

    if (sender.tag >= 0 && sender.tag < (NSInteger)allItems.count) {
        UIBarButtonItem *item = allItems[sender.tag];
        if (item.target && item.action && [item.target respondsToSelector:item.action]) {
            ((void (*)(id, SEL, id))objc_msgSend)(item.target, item.action, item);
        }
    }
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    if (![ThemeManager shared].betaDesignEnabled) return;

    CGRect sf = [[UIApplication sharedApplication] statusBarFrame];
    CGFloat topPad = MIN(sf.size.width, sf.size.height);
    if (topPad < 20.0) topPad = 20.0;
    CGFloat barH = topPad + 56.0;
    CGFloat w = self.view.bounds.size.width;

    self.md3Bar.frame = CGRectMake(0, 0, w, barH);
    self.md3Line.frame = CGRectMake(0, barH - 0.5, w, 0.5);
    CGFloat y = topPad + 8.0;
    CGFloat leftX = self.md3BackBtn.hidden ? 16.0 : 52.0;
    self.md3BackBtn.frame = CGRectMake(6, y, 40, 40);

    CGFloat rightX = w - 8.0;
    for (UIButton *b in self.md3RightBtns) {
        CGFloat bw = b.currentImage ? 40.0 : MAX(44.0, [b.currentTitle sizeWithFont:b.titleLabel.font].width + 16.0);
        rightX -= bw;
        b.frame = CGRectMake(rightX, y, bw, 40);
        rightX -= 4.0;
    }
    self.md3TitleLabel.frame = CGRectMake(leftX, y, MAX(80.0, rightX - leftX - 6.0), 40);

    CGFloat bottomPad = (self.tabBarController && [ThemeManager shared].betaDesignEnabled) ? 68.0 : 0.0;
    CGRect contentFrame = CGRectMake(0, barH, w, self.view.bounds.size.height - barH - bottomPad);
    self.topViewController.view.frame = contentFrame;
    if ([self.topViewController respondsToSelector:@selector(setAutomaticallyAdjustsScrollViewInsets:)]) {
        self.topViewController.automaticallyAdjustsScrollViewInsets = NO;
    }
    if ([self.topViewController isKindOfClass:[UITableViewController class]]) {
        UITableView *tv = ((UITableViewController *)self.topViewController).tableView;
        if (tv.contentOffset.y < -6.0 && tv.contentInset.top == 6.0) {
            tv.contentOffset = CGPointMake(0, -6.0);
        }
    }
}

- (UIStatusBarStyle)preferredStatusBarStyle {
    ThemeManager *tm = [ThemeManager shared];
    if (tm.colorTheme == MICColorThemeDark || (tm.designStyle == MICDesignStyleSkeuomorphic && !tm.betaDesignEnabled)) {
        return UIStatusBarStyleLightContent;
    }
    return UIStatusBarStyleDefault;
}

@end

@interface MICTabBarController : UITabBarController
@property (strong, nonatomic) UIView *md3TabBar;
@property (strong, nonatomic) UIView *md3TopLine;
@property (strong, nonatomic) NSMutableArray *md3Buttons;
@property (strong, nonatomic) NSMutableArray *md3IconViews;
@property (strong, nonatomic) NSMutableArray *md3Labels;
@property (strong, nonatomic) UIView *md3Pill;
- (void)refreshMD3TabBar;
@end

@implementation MICTabBarController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.md3Buttons = [NSMutableArray array];
    self.md3IconViews = [NSMutableArray array];
    self.md3Labels = [NSMutableArray array];

    self.md3TabBar = [[UIView alloc] initWithFrame:CGRectZero];
    self.md3TopLine = [[UIView alloc] initWithFrame:CGRectZero];
    [self.md3TabBar addSubview:self.md3TopLine];

    self.md3Pill = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 56, 30)];
    self.md3Pill.layer.cornerRadius = 15.0;
    [self.md3TabBar addSubview:self.md3Pill];
    [self.view addSubview:self.md3TabBar];
}

- (void)setViewControllers:(NSArray *)viewControllers {
    [super setViewControllers:viewControllers];
    for (UIView *v in self.md3Buttons) [v removeFromSuperview];
    [self.md3Buttons removeAllObjects];
    [self.md3IconViews removeAllObjects];
    [self.md3Labels removeAllObjects];

    NSArray *titles = @[@"Лента", @"Форум", @"Чаты", @"Друзья", @"Профиль"];
    for (NSInteger i = 0; i < (NSInteger)viewControllers.count; i++) {
        UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
        b.tag = i;
        [b addTarget:self action:@selector(tabTap:) forControlEvents:UIControlEventTouchUpInside];

        UIImageView *iv = [[UIImageView alloc] initWithFrame:CGRectZero];
        iv.contentMode = UIViewContentModeCenter;
        iv.userInteractionEnabled = NO;
        [b addSubview:iv];

        UILabel *lbl = [[UILabel alloc] initWithFrame:CGRectZero];
        lbl.textAlignment = NSTextAlignmentCenter;
        lbl.backgroundColor = [UIColor clearColor];
        lbl.text = (i < (NSInteger)titles.count) ? titles[i] : @"";
        lbl.userInteractionEnabled = NO;
        [b addSubview:lbl];

        [self.md3TabBar addSubview:b];
        [self.md3Buttons addObject:b];
        [self.md3IconViews addObject:iv];
        [self.md3Labels addObject:lbl];
    }
    [self refreshMD3TabBar];
}

- (void)tabTap:(UIButton *)sender { self.selectedIndex = sender.tag; [self refreshMD3TabBar]; }
- (void)setSelectedIndex:(NSUInteger)selectedIndex { [super setSelectedIndex:selectedIndex]; [self refreshMD3TabBar]; }

- (void)refreshMD3TabBar {
    ThemeManager *tm = [ThemeManager shared];
    BOOL md3 = tm.betaDesignEnabled;
    self.tabBar.hidden = md3;
    self.md3TabBar.hidden = !md3;
    if (!md3) return;

    [self.view bringSubviewToFront:self.md3TabBar];
    self.md3TabBar.backgroundColor = [tm cellBackgroundColor];
    self.md3TopLine.backgroundColor = [tm outlineColor];
    self.md3Pill.backgroundColor = [tm primaryContainerColor];

    NSArray *icons = @[[MICIcons feedIcon], [MICIcons forumIcon], [MICIcons messagesIcon], [MICIcons friendsIcon], [MICIcons profileIcon]];
    for (NSInteger i = 0; i < (NSInteger)self.md3Buttons.count; i++) {
        BOOL sel = (i == (NSInteger)self.selectedIndex);
        UIImageView *iv = self.md3IconViews[i];
        UILabel *lbl = self.md3Labels[i];
        UIColor *col = sel ? [tm onPrimaryContainerColor] : [tm secondaryTextColor];
        if (i < (NSInteger)icons.count) iv.image = [MICIcons tintImage:icons[i] withColor:col];
        lbl.textColor = sel ? [tm textColor] : [tm secondaryTextColor];
        lbl.font = sel ? [UIFont boldSystemFontOfSize:11] : [UIFont systemFontOfSize:11];
    }
    [self.view setNeedsLayout];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    if (![ThemeManager shared].betaDesignEnabled) return;
    CGFloat w = self.view.bounds.size.width;
    CGFloat h = self.view.bounds.size.height;
    CGFloat barH = 68.0;
    self.md3TabBar.frame = CGRectMake(0, h - barH, w, barH);
    self.md3TopLine.frame = CGRectMake(0, 0, w, 0.5);

    NSInteger cnt = MAX(1, (NSInteger)self.md3Buttons.count);
    CGFloat bw = w / cnt;
    for (NSInteger i = 0; i < cnt; i++) {
        UIButton *b = self.md3Buttons[i];
        UIImageView *iv = self.md3IconViews[i];
        UILabel *lbl = self.md3Labels[i];
        b.frame = CGRectMake(i * bw, 0, bw, barH);
        iv.frame = CGRectMake((bw - 24.0) / 2.0, 11.0, 24.0, 24.0);
        lbl.frame = CGRectMake(2, 42.0, bw - 4, 16.0);
        if (i == (NSInteger)self.selectedIndex) {
            self.md3Pill.frame = CGRectMake(i * bw + (bw - 58.0) / 2.0, 8.0, 58.0, 30.0);
        }
    }
}

@end

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    self.window.backgroundColor = [[ThemeManager shared] backgroundColor];

    FeedViewController *feedVC = [[FeedViewController alloc] initWithStyle:UITableViewStylePlain];
    MICNavController *feedNav = [[MICNavController alloc] initWithRootViewController:feedVC];
    feedNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"Лента" image:[MICIcons feedIcon] tag:0];

    BoardsViewController *boardsVC = [[BoardsViewController alloc] initWithStyle:UITableViewStyleGrouped];
    MICNavController *boardsNav = [[MICNavController alloc] initWithRootViewController:boardsVC];
    boardsNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"Форум" image:[MICIcons forumIcon] tag:1];

    DialogsViewController *dialogsVC = [[DialogsViewController alloc] initWithStyle:UITableViewStylePlain];
    MICNavController *dialogsNav = [[MICNavController alloc] initWithRootViewController:dialogsVC];
    dialogsNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"Сообщения" image:[MICIcons messagesIcon] tag:2];

    SocialViewController *socialVC = [[SocialViewController alloc] initWithStyle:UITableViewStylePlain];
    MICNavController *socialNav = [[MICNavController alloc] initWithRootViewController:socialVC];
    socialNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"Друзья" image:[MICIcons friendsIcon] tag:3];

    ProfileViewController *profileVC = [[ProfileViewController alloc] initWithStyle:UITableViewStyleGrouped];
    MICNavController *profileNav = [[MICNavController alloc] initWithRootViewController:profileVC];
    profileNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"Профиль" image:[MICIcons profileIcon] tag:4];

    MICTabBarController *tabBar = [[MICTabBarController alloc] init];
    tabBar.viewControllers = @[feedNav, boardsNav, dialogsNav, socialNav, profileNav];

    self.window.rootViewController = tabBar;
    [[ThemeManager shared] applyToWindow:self.window];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(themeChanged) name:MICThemeDidChangeNotification object:nil];

    [self updateBadge];
    [self.window makeKeyAndVisible];
    return YES;
}

- (void)updateBadge {
    [[ApiService sharedService] getImUnreadCountWithCompletion:^(NSInteger total) {
        [UIApplication sharedApplication].applicationIconBadgeNumber = total;
        if ([self.window.rootViewController isKindOfClass:[UITabBarController class]]) {
            UITabBarController *tab = (UITabBarController *)self.window.rootViewController;
            UIViewController *msgTab = tab.viewControllers[2];
            msgTab.tabBarItem.badgeValue = total > 0 ? [NSString stringWithFormat:@"%ld", (long)total] : nil;
        }
    }];
}

- (void)applicationDidBecomeActive:(UIApplication *)application { [self updateBadge]; }

- (void)themeChanged {
    [[ThemeManager shared] applyToWindow:self.window];
    if ([self.window.rootViewController isKindOfClass:[MICTabBarController class]]) {
        MICTabBarController *tab = (MICTabBarController *)self.window.rootViewController;
        [tab refreshMD3TabBar];
        for (UIViewController *vc in tab.viewControllers) {
            if ([vc isKindOfClass:[MICNavController class]]) {
                MICNavController *nav = (MICNavController *)vc;
                [nav refreshMD3Bar];
                if ([nav.topViewController isKindOfClass:[UITableViewController class]]) {
                    UITableView *tv = ((UITableViewController *)nav.topViewController).tableView;
                    tv.contentInset = [ThemeManager shared].betaDesignEnabled ? UIEdgeInsetsMake(6, 0, 16, 0) : UIEdgeInsetsZero;
                }
            }
            if ([vc respondsToSelector:@selector(setNeedsStatusBarAppearanceUpdate)]) [vc setNeedsStatusBarAppearanceUpdate];
        }
    }
}

@end