#import "ChatViewController.h"
#import "ApiService.h"
#import "Models.h"
#import "ThemeManager.h"
#import "MICSmileys.h"

@interface ChatViewController () <UIAlertViewDelegate>
@property (copy, nonatomic) NSString *withUser;
@property (strong, nonatomic) NSArray *messages;
@property (strong, nonatomic) UIButton *fab;
@end

@implementation ChatViewController

- (instancetype)initWithUser:(NSString *)withUser {
    self = [super initWithStyle:UITableViewStylePlain];
    if (self) { _withUser = [withUser copy]; }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.withUser;
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) self.edgesForExtendedLayout = UIRectEdgeNone;
    UIBarButtonItem *sendBtn = [[UIBarButtonItem alloc] initWithTitle:@"Написать" style:UIBarButtonItemStyleDone target:self action:@selector(sendTap)];
    UIBarButtonItem *refBtn = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemRefresh target:self action:@selector(loadChat)];
    self.navigationItem.rightBarButtonItems = @[sendBtn, refBtn];
    self.fab = [[ThemeManager shared] makeFABWithTitle:@"✎" target:self action:@selector(sendTap)];
    [self.tableView addSubview:self.fab];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(applyTheme) name:MICThemeDidChangeNotification object:nil];
    [self applyTheme];
    [self loadChat];
}

- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }
- (void)applyTheme {
    ThemeManager *tm = [ThemeManager shared];
    [tm applyToTableView:self.tableView];
    [tm layoutFAB:self.fab inTableView:self.tableView];
}
- (void)viewDidLayoutSubviews { [super viewDidLayoutSubviews]; [[ThemeManager shared] layoutFAB:self.fab inTableView:self.tableView]; }
- (void)scrollViewDidScroll:(UIScrollView *)scrollView { [[ThemeManager shared] layoutFAB:self.fab inTableView:self.tableView]; }

- (void)loadChat {
    [[ApiService sharedService] getImConversationWithUser:self.withUser beforeTimestamp:0 limit:50 completion:^(NSArray *messages, NSString *errorMessage) {
        if (errorMessage) { [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:errorMessage delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show]; return; }
        self.messages = messages;
        [self.tableView reloadData];
    }];
}

- (void)sendTap {
    UIAlertView *av = [[UIAlertView alloc] initWithTitle:self.withUser message:@"Введите сообщение:" delegate:self cancelButtonTitle:@"Отмена" otherButtonTitles:@"Отправить", nil];
    av.alertViewStyle = UIAlertViewStylePlainTextInput;
    [av show];
}

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex == 1) {
        NSString *text = [alertView textFieldAtIndex:0].text ?: @"";
        if (text.length == 0) return;
        [[ApiService sharedService] sendImToUser:self.withUser subject:@"Сообщение" message:text completion:^(BOOL success, NSString *errorMessage) {
            if (!success) [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:errorMessage delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
            else [self loadChat];
        }];
    }
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return self.messages.count; }

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    MICDM *dm = self.messages[indexPath.row];
    CGFloat w = MAX(180.0, tableView.bounds.size.width - 68.0);
    NSAttributedString *attr = [MICSmileys attributedStringForBBCode:dm.body font:[UIFont systemFontOfSize:14] textColor:[UIColor blackColor]];
    CGRect r = [attr boundingRectWithSize:CGSizeMake(w, 10000) options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading context:nil];
    return MAX(58.0, ceil(r.size.height) + 46.0);
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    ThemeManager *tm = [ThemeManager shared];
    MICDM *dm = self.messages[indexPath.row];
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.textLabel.font = [UIFont boldSystemFontOfSize:12];
    cell.detailTextLabel.numberOfLines = 0;

    if (tm.betaDesignEnabled) {
        UIView *card = [tm prepareMD3CardInCell:cell];
        CGFloat w = tableView.bounds.size.width;
        card.frame = dm.isMine ? CGRectMake(44, 4, w - 54, cell.contentView.bounds.size.height - 8) : CGRectMake(10, 4, w - 54, cell.contentView.bounds.size.height - 8);
        card.backgroundColor = dm.isMine ? [tm primaryContainerColor] : [tm cellBackgroundColor];
        UIColor *txtCol = dm.isMine ? [tm onPrimaryContainerColor] : [tm textColor];
        cell.textLabel.textColor = txtCol;
        cell.textLabel.text = [NSString stringWithFormat:@"%@ • %@", dm.isMine ? @"Вы" : (dm.fromUser ?: self.withUser), [ApiService formatDate:dm.time]];
        cell.detailTextLabel.attributedText = [MICSmileys attributedStringForBBCode:dm.body font:[UIFont systemFontOfSize:14] textColor:txtCol];
    } else {
        cell.backgroundColor = [tm cellBackgroundColor];
        cell.textLabel.textColor = [tm secondaryTextColor];
        cell.textLabel.text = [NSString stringWithFormat:@"%@ (%@)", dm.isMine ? @"Вы" : (dm.fromUser ?: self.withUser), [ApiService formatDate:dm.time]];
        cell.detailTextLabel.attributedText = [MICSmileys attributedStringForBBCode:dm.body font:[UIFont systemFontOfSize:14] textColor:[tm textColor]];
    }
    return cell;
}

@end