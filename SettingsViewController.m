#import "SettingsViewController.h"
#import "ThemeManager.h"

@implementation SettingsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Настройки";
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(applyTheme) name:MICThemeDidChangeNotification object:nil];
    [self applyTheme];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)applyTheme {
    [[ThemeManager shared] applyToTableView:self.tableView];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 3;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    if (section == 0) return @"Стиль и дизайн";
    if (section == 1) return @"Тема";
    return @"Настройки профиля";
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (section == 0 || section == 1) return 2;
    return 1;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    ThemeManager *tm = [ThemeManager shared];
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    cell.backgroundColor = [tm cellBackgroundColor];
    cell.textLabel.textColor = [tm textColor];
    cell.detailTextLabel.textColor = [tm secondaryTextColor];

    if (indexPath.section == 0) {
        if (indexPath.row == 0) {
            cell.textLabel.text = @"Современный (iOS 7+)";
            cell.accessoryType = (tm.designStyle == MICDesignStyleModern) ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
        } else {
            cell.textLabel.text = @"Скевоморфизм (iOS 6)";
            cell.accessoryType = (tm.designStyle == MICDesignStyleSkeuomorphic) ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
        }
    } else if (indexPath.section == 1) {
        if (indexPath.row == 0) {
            cell.textLabel.text = @"Светлая";
            cell.accessoryType = (tm.colorTheme == MICColorThemeLight) ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
        } else {
            cell.textLabel.text = @"Тёмная";
            cell.accessoryType = (tm.colorTheme == MICColorThemeDark) ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
        }
    } else {
        cell.textLabel.text = @"Смена ника, пароля, аватарки";
        cell.detailTextLabel.text = @"Открыть настройки профиля на сайте";
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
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
    } else {
        [[UIApplication sharedApplication] openURL:[NSURL URLWithString:@"http://myintcountry.ru/index.php?action=profile"]];
    }
}

@end