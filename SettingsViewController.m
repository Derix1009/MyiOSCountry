#import "SettingsViewController.h"
#import "ThemeManager.h"
#import "EditProfileViewController.h"
#import "ApiService.h"

@implementation SettingsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Настройки";
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) self.edgesForExtendedLayout = UIRectEdgeNone;
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(applyTheme) name:MICThemeDidChangeNotification object:nil];
    [self applyTheme];
}
- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }
- (void)applyTheme { [[ThemeManager shared] applyToTableView:self.tableView]; }

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return [ThemeManager shared].betaUnlocked ? 4 : 3;
}
- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (section == 0) return @"Стиль и дизайн";
    if (section == 1) return @"Тема";
    if (section == 2) return @"Профиль";
    return @"Экспериментально";
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return (section < 2) ? 2 : 1;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    ThemeManager *tm = [ThemeManager shared];
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    cell.backgroundColor = [tm cellBackgroundColor];
    cell.textLabel.textColor = [tm textColor];
    cell.textLabel.adjustsFontSizeToFitWidth = YES;
    cell.detailTextLabel.textColor = [tm secondaryTextColor];
    if (indexPath.section == 0) {
        cell.textLabel.text = (indexPath.row == 0) ? @"Современный (iOS 7+)" : @"Скевоморфизм (iOS 6)";
        BOOL sel = (indexPath.row == 0) ? (tm.designStyle == MICDesignStyleModern) : (tm.designStyle == MICDesignStyleSkeuomorphic);
        cell.accessoryType = sel ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    } else if (indexPath.section == 1) {
        cell.textLabel.text = (indexPath.row == 0) ? @"Светлая" : @"Тёмная";
        BOOL sel = (indexPath.row == 0) ? (tm.colorTheme == MICColorThemeLight) : (tm.colorTheme == MICColorThemeDark);
        cell.accessoryType = sel ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    } else if (indexPath.section == 2) {
        cell.textLabel.text = @"Профиль и пароль";
        cell.detailTextLabel.text = @"Имя, город, подпись, смена пароля";
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    } else {
        cell.textLabel.text = @"BETA дизайн (Material Design 3)";
        cell.detailTextLabel.text = @"Палитра, карточки, FAB и чипы MD3";
        cell.accessoryType = tm.betaDesignEnabled ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    ThemeManager *tm = [ThemeManager shared];
    if (indexPath.section == 0) {
        tm.designStyle = (indexPath.row == 0) ? MICDesignStyleModern : MICDesignStyleSkeuomorphic;
    } else if (indexPath.section == 1) {
        tm.colorTheme = (indexPath.row == 0) ? MICColorThemeLight : MICColorThemeDark;
    } else if (indexPath.section == 2) {
        if (![[ApiService sharedService] isLoggedIn]) {
            [[[UIAlertView alloc] initWithTitle:@"Вход" message:@"Сначала войдите в аккаунт" delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
            return;
        }
        EditProfileViewController *vc = [[EditProfileViewController alloc] initWithStyle:UITableViewStyleGrouped];
        [self.navigationController pushViewController:vc animated:YES];
    } else {
        tm.betaDesignEnabled = !tm.betaDesignEnabled;
    }
}

@end