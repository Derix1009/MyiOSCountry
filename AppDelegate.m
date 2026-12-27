#import "AppDelegate.h"
#import "FeedViewController.h"
#import "BoardsViewController.h"
#import "DialogsViewController.h"
#import "SocialViewController.h"
#import "ProfileViewController.h"
#import "MICIcons.h"
#import "ThemeManager.h"
#import "ApiService.h"

@interface MICNavController : UINavigationController
@end

@implementation MICNavController
- (UIStatusBarStyle)preferredStatusBarStyle {
    ThemeManager *tm = [ThemeManager shared];
    if (tm.colorTheme == MICColorThemeDark || tm.designStyle == MICDesignStyleSkeuomorphic) {
        return UIStatusBarStyleLightContent;
    }
    return UIStatusBarStyleDefault;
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

    UITabBarController *tabBar = [[UITabBarController alloc] init];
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

- (void)applicationDidBecomeActive:(UIApplication *)application {
    [self updateBadge];
}

- (void)themeChanged {
    [[ThemeManager shared] applyToWindow:self.window];
    if ([self.window.rootViewController isKindOfClass:[UITabBarController class]]) {
        UITabBarController *tab = (UITabBarController *)self.window.rootViewController;
        for (UIViewController *vc in tab.viewControllers) {
            if ([vc respondsToSelector:@selector(setNeedsStatusBarAppearanceUpdate)]) {
                [vc setNeedsStatusBarAppearanceUpdate];
            }
        }
    }
}

@end