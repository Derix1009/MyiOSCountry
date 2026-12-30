#import "AboutViewController.h"
#import "ThemeManager.h"
#import "MICIcons.h"
#import <sys/utsname.h>

@interface AboutViewController ()
@property (assign, nonatomic) NSInteger versionTapCount;
@end

@implementation AboutViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"О приложении";
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) self.edgesForExtendedLayout = UIRectEdgeNone;
    [self setupHeader];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(applyTheme) name:MICThemeDidChangeNotification object:nil];
    [self applyTheme];
}

- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }

- (void)applyTheme {
    [self setupHeader];
    [[ThemeManager shared] applyToTableView:self.tableView];
}

- (void)setupHeader {
    ThemeManager *tm = [ThemeManager shared];
    CGFloat w = self.view.bounds.size.width;
    UIView *wrap = [[UIView alloc] initWithFrame:CGRectMake(0, 0, w, 132)];
    wrap.autoresizingMask = UIViewAutoresizingFlexibleWidth;

    UIView *card = [[UIView alloc] initWithFrame:CGRectMake(12, 10, w - 24, 112)];
    card.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    card.layer.cornerRadius = 18.0;
    card.layer.borderWidth = 1.0;
    card.layer.borderColor = [tm outlineColor].CGColor;
    card.backgroundColor = [tm cellBackgroundColor];
    card.clipsToBounds = YES;
    [wrap addSubview:card];

    UIImage *pcImg = [UIImage imageNamed:@"pc_profile.png"];
    if (pcImg) {
        CGFloat cw = card.bounds.size.width;
        for (int i = 0; i < 6; i++) {
            CGFloat sz = 24.0 + (i % 3) * 6.0;
            CGFloat x = (cw / 6.0) * i + 10.0;
            UIImageView *iv = [[UIImageView alloc] initWithFrame:CGRectMake(x, -sz - (i * 18.0), sz, sz)];
            iv.image = pcImg;
            iv.alpha = 0.25;
            iv.contentMode = UIViewContentModeScaleAspectFit;
            [card addSubview:iv];
            [UIView animateWithDuration:(3.2 + (i % 3) * 0.8) delay:(i * 0.35) options:UIViewAnimationOptionRepeat | UIViewAnimationOptionCurveLinear animations:^{
                iv.frame = CGRectMake(x, 125.0, sz, sz);
                iv.transform = CGAffineTransformMakeRotation((i % 2 == 0) ? 0.35 : -0.35);
            } completion:nil];
        }
    }

    UILabel *titleLbl = [[UILabel alloc] initWithFrame:CGRectMake(16, 18, card.bounds.size.width - 32, 28)];
    titleLbl.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    titleLbl.textAlignment = NSTextAlignmentCenter;
    titleLbl.font = [UIFont boldSystemFontOfSize:22];
    titleLbl.textColor = [tm textColor];
    titleLbl.backgroundColor = [UIColor clearColor];
    titleLbl.text = @"MyiOSCountry \uF8FF";
    [card addSubview:titleLbl];

    UILabel *authorLbl = [[UILabel alloc] initWithFrame:CGRectMake(16, 48, card.bounds.size.width - 32, 20)];
    authorLbl.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    authorLbl.textAlignment = NSTextAlignmentCenter;
    authorLbl.font = [UIFont systemFontOfSize:15];
    authorLbl.textColor = [tm secondaryTextColor];
    authorLbl.backgroundColor = [UIColor clearColor];
    authorLbl.text = @"by Derix :)";
    [card addSubview:authorLbl];

    NSString *ver = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"] ?: @"1.1.0";
    UILabel *verLbl = [[UILabel alloc] initWithFrame:CGRectMake(16, 72, card.bounds.size.width - 32, 26)];
    verLbl.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    verLbl.textAlignment = NSTextAlignmentCenter;
    verLbl.font = [UIFont systemFontOfSize:13];
    verLbl.textColor = [tm accentColor];
    verLbl.backgroundColor = [UIColor clearColor];
    verLbl.userInteractionEnabled = YES;
    verLbl.text = [NSString stringWithFormat:@"Версия %@%@", ver, tm.betaDesignEnabled ? @" • Material Design 3" : @""];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(versionTap)];
    [verLbl addGestureRecognizer:tap];
    [card addSubview:verLbl];

    self.tableView.tableHeaderView = wrap;
}

- (void)versionTap {
    self.versionTapCount++;
    if (self.versionTapCount >= 5) {
        self.versionTapCount = 0;
        ThemeManager *tm = [ThemeManager shared];
        tm.designStyle = (tm.designStyle == MICDesignStyleMD3) ? MICDesignStyleModern : MICDesignStyleMD3;
        [[[UIAlertView alloc] initWithTitle:@"Дизайн переключён" message:tm.betaDesignEnabled ? @"Material Design 3 включён!" : @"Включён Стандартный дизайн!" delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
    }
}

+ (NSString *)deviceModelName {
    struct utsname systemInfo;
    uname(&systemInfo);
    NSString *code = [NSString stringWithCString:systemInfo.machine encoding:NSUTF8StringEncoding];
    NSDictionary *map = @{
        @"iPhone1,2": @"iPhone 3G", @"iPhone2,1": @"iPhone 3GS",
        @"iPhone3,1": @"iPhone 4", @"iPhone3,2": @"iPhone 4", @"iPhone3,3": @"iPhone 4",
        @"iPhone4,1": @"iPhone 4S", @"iPhone5,1": @"iPhone 5", @"iPhone5,2": @"iPhone 5",
        @"iPhone5,3": @"iPhone 5c", @"iPhone5,4": @"iPhone 5c",
        @"iPhone6,1": @"iPhone 5s", @"iPhone6,2": @"iPhone 5s",
        @"iPhone7,2": @"iPhone 6", @"iPhone7,1": @"iPhone 6 Plus",
        @"iPhone8,1": @"iPhone 6s", @"iPhone8,2": @"iPhone 6s Plus", @"iPhone8,4": @"iPhone SE",
        @"iPhone9,1": @"iPhone 7", @"iPhone9,3": @"iPhone 7", @"iPhone9,2": @"iPhone 7 Plus", @"iPhone9,4": @"iPhone 7 Plus",
        @"iPhone10,1": @"iPhone 8", @"iPhone10,4": @"iPhone 8", @"iPhone10,2": @"iPhone 8 Plus", @"iPhone10,5": @"iPhone 8 Plus",
        @"iPhone10,3": @"iPhone X", @"iPhone10,6": @"iPhone X",
        @"iPhone11,2": @"iPhone XS", @"iPhone11,4": @"iPhone XS Max", @"iPhone11,6": @"iPhone XS Max", @"iPhone11,8": @"iPhone XR",
        @"iPhone12,1": @"iPhone 11", @"iPhone12,3": @"iPhone 11 Pro", @"iPhone12,5": @"iPhone 11 Pro Max",
        @"iPhone13,2": @"iPhone 12", @"iPhone14,5": @"iPhone 13", @"iPhone14,7": @"iPhone 14",
        @"iPad4,1": @"iPad Air", @"iPad4,2": @"iPad Air", @"iPad4,4": @"iPad mini 2", @"iPad4,5": @"iPad mini 2"
    };
    return map[code] ?: code;
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return 2; }
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return section == 0 ? 3 : 2; }
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return (indexPath.section == 0) ? 54.0 : 64.0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    ThemeManager *tm = [ThemeManager shared];
    if (indexPath.section == 0) {
        UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:nil];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        [tm prepareMD3CardInCell:cell];
        cell.textLabel.textColor = [tm textColor];
        cell.detailTextLabel.textColor = [tm secondaryTextColor];
        if (indexPath.row == 0) { cell.textLabel.text = @"Устройство"; cell.detailTextLabel.text = [AboutViewController deviceModelName]; }
        else if (indexPath.row == 1) { cell.textLabel.text = @"Версия iOS"; cell.detailTextLabel.text = [[UIDevice currentDevice] systemVersion]; }
        else {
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
    [tm prepareMD3CardInCell:cell];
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