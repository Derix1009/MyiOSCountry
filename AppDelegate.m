#import "AppDelegate.h"
#import "BoardsViewController.h"
#import "DialogsViewController.h"
#import "ProfileViewController.h"
#import "MICIcons.h"
#import "ThemeManager.h"

@implementation AppDelegate

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    self.window = [[UIWindow alloc] initWithFrame:[[UIScreen mainScreen] bounds]];
    self.window.backgroundColor = [[ThemeManager shared] backgroundColor];

    BoardsViewController *boardsVC = [[BoardsViewController alloc] initWithStyle:UITableViewStyleGrouped];
    UINavigationController *boardsNav = [[UINavigationController alloc] initWithRootViewController:boardsVC];
    boardsNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"Форум" image:[MICIcons forumIcon] tag:0];

    DialogsViewController *dialogsVC = [[DialogsViewController alloc] initWithStyle:UITableViewStylePlain];
    UINavigationController *dialogsNav = [[UINavigationController alloc] initWithRootViewController:dialogsVC];
    dialogsNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"Сообщения" image:[MICIcons messagesIcon] tag:1];

    ProfileViewController *profileVC = [[ProfileViewController alloc] initWithStyle:UITableViewStyleGrouped];
    UINavigationController *profileNav = [[UINavigationController alloc] initWithRootViewController:profileVC];
    profileNav.tabBarItem = [[UITabBarItem alloc] initWithTitle:@"Профиль" image:[MICIcons profileIcon] tag:2];

    UITabBarController *tabBar = [[UITabBarController alloc] init];
    tabBar.viewControllers = @[boardsNav, dialogsNav, profileNav];

    self.window.rootViewController = tabBar;
    [[ThemeManager shared] applyToWindow:self.window];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(themeChanged) name:MICThemeDidChangeNotification object:nil];

    [self.window makeKeyAndVisible];
    return YES;
}

- (void)themeChanged {
    [[ThemeManager shared] applyToWindow:self.window];
}

@end