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

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 3; }
- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (section == 0) return @"Стиль и дизайн";
    if (section == 1) return @"Тема";
    return @"Профиль";
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0) return 3;
    if (section == 1) return 2;
    return 1;
}
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return [ThemeManager shared].betaDesignEnabled ? 66.0 : 48.0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    ThemeManager *tm = [ThemeManager shared];
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    [tm prepareMD3CardInCell:cell];
    cell.textLabel.textColor = [tm textColor];
    cell.textLabel.adjustsFontSizeToFitWidth = YES;
    cell.detailTextLabel.textColor = [tm secondaryTextColor];
    if (indexPath.section == 0) {
        if (indexPath.row == 0) {
            cell.textLabel.text = @"Material Design 3";
            cell.detailTextLabel.text = @"Карточки, пилюли и анимации";
            cell.accessoryType = (tm.designStyle == MICDesignStyleMD3) ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
        } else if (indexPath.row == 1) {
            cell.textLabel.text = @"Стандартный";
            cell.detailTextLabel.text = @"Обычный современный дизайн iOS";
            cell.accessoryType = (tm.designStyle == MICDesignStyleModern) ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
        } else {
            cell.textLabel.text = @"Скевоморфизм";
            cell.detailTextLabel.text = @"Классический стиль iOS 6";
            cell.accessoryType = (tm.designStyle == MICDesignStyleSkeuomorphic) ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
        }
    } else if (indexPath.section == 1) {
        cell.textLabel.text = (indexPath.row == 0) ? @"Светлая" : @"Тёмная";
        BOOL sel = (indexPath.row == 0) ? (tm.colorTheme == MICColorThemeLight) : (tm.colorTheme == MICColorThemeDark);
        cell.accessoryType = sel ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    } else {
        cell.textLabel.text = @"Профиль и пароль";
        cell.detailTextLabel.text = @"Имя, город, подпись, смена пароля";
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    ThemeManager *tm = [ThemeManager shared];
    if (indexPath.section == 0) {
        if (indexPath.row == 0) tm.designStyle = MICDesignStyleMD3;
        else if (indexPath.row == 1) tm.designStyle = MICDesignStyleModern;
        else tm.designStyle = MICDesignStyleSkeuomorphic;
    } else if (indexPath.section == 1) {
        tm.colorTheme = (indexPath.row == 0) ? MICColorThemeLight : MICColorThemeDark;
    } else {
        if (![[ApiService sharedService] isLoggedIn]) {
            [[[UIAlertView alloc] initWithTitle:@"Вход" message:@"Сначала войдите в аккаунт" delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
            return;
        }
        EditProfileViewController *vc = [[EditProfileViewController alloc] initWithStyle:UITableViewStyleGrouped];
        [self.navigationController pushViewController:vc animated:YES];
    }
}

@end