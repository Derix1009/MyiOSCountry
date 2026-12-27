#import "AboutViewController.h"
#import "ThemeManager.h"
#import "MICIcons.h"
#import <sys/utsname.h>

@implementation AboutViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"О приложении";
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    [self setupHeader];
    [[ThemeManager shared] applyToTableView:self.tableView];
}

- (void)setupHeader {
    ThemeManager *tm = [ThemeManager shared];
    UIView *header = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.view.bounds.size.width, 100)];
    header.autoresizingMask = UIViewAutoresizingFlexibleWidth;

    UILabel *titleLbl = [[UILabel alloc] initWithFrame:CGRectMake(16, 16, header.bounds.size.width - 32, 28)];
    titleLbl.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    titleLbl.textAlignment = NSTextAlignmentCenter;
    titleLbl.font = [UIFont boldSystemFontOfSize:22];
    titleLbl.textColor = [tm textColor];
    titleLbl.backgroundColor = [UIColor clearColor];
    titleLbl.text = @"MyiOSCountry \uF8FF";
    [header addSubview:titleLbl];

    UILabel *authorLbl = [[UILabel alloc] initWithFrame:CGRectMake(16, 46, header.bounds.size.width - 32, 20)];
    authorLbl.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    authorLbl.textAlignment = NSTextAlignmentCenter;
    authorLbl.font = [UIFont systemFontOfSize:15];
    authorLbl.textColor = [tm secondaryTextColor];
    authorLbl.backgroundColor = [UIColor clearColor];
    authorLbl.text = @"by Derix :)";
    [header addSubview:authorLbl];

    NSString *ver = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"] ?: @"1.0";
    UILabel *verLbl = [[UILabel alloc] initWithFrame:CGRectMake(16, 68, header.bounds.size.width - 32, 18)];
    verLbl.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    verLbl.textAlignment = NSTextAlignmentCenter;
    verLbl.font = [UIFont systemFontOfSize:13];
    verLbl.textColor = [tm secondaryTextColor];
    verLbl.backgroundColor = [UIColor clearColor];
    verLbl.text = [NSString stringWithFormat:@"Версия %@", ver];
    [header addSubview:verLbl];

    self.tableView.tableHeaderView = header;
}

+ (NSString *)deviceModelName {
    struct utsname systemInfo;
    uname(&systemInfo);
    NSString *code = [NSString stringWithCString:systemInfo.machine encoding:NSUTF8StringEncoding];
    NSDictionary *map = @{
        @"iPhone1,2": @"iPhone 3G",
        @"iPhone2,1": @"iPhone 3GS",
        @"iPhone3,1": @"iPhone 4", @"iPhone3,2": @"iPhone 4", @"iPhone3,3": @"iPhone 4",
        @"iPhone4,1": @"iPhone 4S",
        @"iPhone5,1": @"iPhone 5", @"iPhone5,2": @"iPhone 5",
        @"iPhone5,3": @"iPhone 5c", @"iPhone5,4": @"iPhone 5c",
        @"iPhone6,1": @"iPhone 5s", @"iPhone6,2": @"iPhone 5s",
        @"iPhone7,2": @"iPhone 6", @"iPhone7,1": @"iPhone 6 Plus",
        @"iPhone8,1": @"iPhone 6s", @"iPhone8,2": @"iPhone 6s Plus",
        @"iPhone8,4": @"iPhone SE",
        @"iPhone9,1": @"iPhone 7", @"iPhone9,3": @"iPhone 7",
        @"iPhone9,2": @"iPhone 7 Plus", @"iPhone9,4": @"iPhone 7 Plus",
        @"iPhone10,1": @"iPhone 8", @"iPhone10,4": @"iPhone 8",
        @"iPhone10,2": @"iPhone 8 Plus", @"iPhone10,5": @"iPhone 8 Plus",
        @"iPhone10,3": @"iPhone X", @"iPhone10,6": @"iPhone X",
        @"iPhone11,2": @"iPhone XS", @"iPhone11,4": @"iPhone XS Max", @"iPhone11,6": @"iPhone XS Max",
        @"iPhone11,8": @"iPhone XR",
        @"iPhone12,1": @"iPhone 11", @"iPhone12,3": @"iPhone 11 Pro", @"iPhone12,5": @"iPhone 11 Pro Max",
        @"iPhone12,8": @"iPhone SE (2nd gen)",
        @"iPhone13,1": @"iPhone 12 mini", @"iPhone13,2": @"iPhone 12", @"iPhone13,3": @"iPhone 12 Pro", @"iPhone13,4": @"iPhone 12 Pro Max",
        @"iPhone14,4": @"iPhone 13 mini", @"iPhone14,5": @"iPhone 13", @"iPhone14,2": @"iPhone 13 Pro", @"iPhone14,3": @"iPhone 13 Pro Max",
        @"iPhone14,6": @"iPhone SE (3rd gen)",
        @"iPhone14,7": @"iPhone 14", @"iPhone14,8": @"iPhone 14 Plus", @"iPhone15,2": @"iPhone 14 Pro", @"iPhone15,3": @"iPhone 14 Pro Max"
    };
    return map[code] ?: code;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 2;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return section == 0 ? 3 : 2;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    ThemeManager *tm = [ThemeManager shared];
    if (indexPath.section == 0) {
        UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.backgroundColor = [tm cellBackgroundColor];
        cell.textLabel.textColor = [tm textColor];
        cell.detailTextLabel.textColor = [tm secondaryTextColor];
        if (indexPath.row == 0) {
            cell.textLabel.text = @"Телефон";
            cell.detailTextLabel.text = [AboutViewController deviceModelName];
        } else if (indexPath.row == 1) {
            cell.textLabel.text = @"Версия iOS";
            cell.detailTextLabel.text = [[UIDevice currentDevice] systemVersion];
        } else {
            cell.textLabel.text = @"Архитектура";
#if defined(__LP64__)
            cell.detailTextLabel.text = @"arm64";
#else
            cell.detailTextLabel.text = @"armv7";
#endif
        }
        return cell;
    }

    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    cell.backgroundColor = [tm cellBackgroundColor];
    cell.textLabel.textColor = [tm textColor];
    cell.detailTextLabel.textColor = [tm secondaryTextColor];

    if (indexPath.row == 0) {
        cell.imageView.image = [MICIcons githubIconWithColor:[tm textColor]];
        cell.textLabel.text = @"Разработчик";
        cell.detailTextLabel.text = @"github.com/Derix1009";
    } else {
        cell.imageView.image = [MICIcons telegramIcon];
        cell.textLabel.text = @"Новости и обновления";
        cell.detailTextLabel.text = @"@teacher_jailbreak";
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.section == 1) {
        NSString *url = (indexPath.row == 0) ? @"https://github.com/Derix1009" : @"https://t.me/teacher_jailbreak";
        [[UIApplication sharedApplication] openURL:[NSURL URLWithString:url]];
    }
}

@end