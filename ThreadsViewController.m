#import "ThreadsViewController.h"
#import "ApiService.h"
#import "MessagesViewController.h"
#import "ThemeManager.h"
#import "MICBBCodeToolbar.h"

@interface MICNewThreadVC : UIViewController <UITextFieldDelegate>
@property (copy, nonatomic) NSString *boardId;
@property (copy, nonatomic) void (^onCreated)(void);
@property (strong, nonatomic) UITextField *subjectField;
@property (strong, nonatomic) UITextView *bodyView;
@end

@implementation MICNewThreadVC
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Новая тема";
    ThemeManager *tm = [ThemeManager shared];
    self.view.backgroundColor = [tm backgroundColor];
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) self.edgesForExtendedLayout = UIRectEdgeNone;
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemCancel target:self action:@selector(cancelTap)];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"Создать" style:UIBarButtonItemStyleDone target:self action:@selector(sendTap)];

    self.subjectField = [[UITextField alloc] initWithFrame:CGRectZero];
    self.subjectField.borderStyle = UITextBorderStyleRoundedRect;
    self.subjectField.placeholder = @"Заголовок темы";
    self.subjectField.backgroundColor = [tm cellBackgroundColor];
    self.subjectField.textColor = [tm textColor];
    self.subjectField.returnKeyType = UIReturnKeyNext;
    self.subjectField.delegate = self;
    [self.view addSubview:self.subjectField];

    self.bodyView = [[UITextView alloc] initWithFrame:CGRectZero];
    self.bodyView.font = [UIFont systemFontOfSize:15];
    self.bodyView.backgroundColor = [tm cellBackgroundColor];
    self.bodyView.textColor = [tm textColor];
    self.bodyView.layer.borderColor = [tm outlineColor].CGColor;
    self.bodyView.layer.borderWidth = 1.0;
    self.bodyView.layer.cornerRadius = 10.0;
    self.bodyView.inputAccessoryView = [MICBBCodeToolbar toolbarForTextView:self.bodyView parentView:self.view];
    [self.view addSubview:self.bodyView];
}
- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat top = 12, bottom = 12, left = 12, right = 12;
    UIEdgeInsets ins = UIEdgeInsetsZero;
    SEL saSel = NSSelectorFromString(@"safeAreaInsets");
    if ([self.view respondsToSelector:saSel]) {
        NSMethodSignature *sig = [self.view methodSignatureForSelector:saSel];
        NSInvocation *inv = [NSInvocation invocationWithMethodSignature:sig];
        [inv setSelector:saSel]; [inv setTarget:self.view]; [inv invoke]; [inv getReturnValue:&ins];
    }
    top += ins.top; bottom += ins.bottom; left += ins.left; right += ins.right;
    CGFloat w = self.view.bounds.size.width - left - right;
    CGFloat maxH = self.view.bounds.size.height - top - bottom - 54;
    self.subjectField.frame = CGRectMake(left, top, w, 36);
    self.bodyView.frame = CGRectMake(left, top + 44, w, MIN(150.0, MAX(90.0, maxH)));
}
- (BOOL)textFieldShouldReturn:(UITextField *)textField { [self.bodyView becomeFirstResponder]; return YES; }
- (void)cancelTap { [self dismissViewControllerAnimated:YES completion:nil]; }
- (void)sendTap {
    NSString *subj = self.subjectField.text ?: @"";
    NSString *msg = self.bodyView.text ?: @"";
    if (subj.length == 0 || msg.length == 0) {
        [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:@"Заполните заголовок и текст" delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
        return;
    }
    self.navigationItem.rightBarButtonItem.enabled = NO;
    [[ApiService sharedService] createThreadInBoard:self.boardId subject:subj message:msg completion:^(NSString *threadId, NSString *errorMessage) {
        self.navigationItem.rightBarButtonItem.enabled = YES;
        if (errorMessage) [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:errorMessage delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
        else { if (self.onCreated) self.onCreated(); [self dismissViewControllerAnimated:YES completion:nil]; }
    }];
}
@end

@interface ThreadsViewController ()
@property (strong, nonatomic) MICBoard *board;
@property (strong, nonatomic) NSMutableArray *threads;
@property (assign, nonatomic) BOOL hasMore;
@property (strong, nonatomic) UIButton *fab;
@end

@implementation ThreadsViewController

- (instancetype)initWithBoard:(MICBoard *)board {
    self = [super initWithStyle:UITableViewStylePlain];
    if (self) { _board = board; _threads = [NSMutableArray array]; }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.board.name;
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) self.edgesForExtendedLayout = UIRectEdgeNone;
    if (NSClassFromString(@"UIRefreshControl")) {
        UIRefreshControl *rc = [[UIRefreshControl alloc] init];
        [rc addTarget:self action:@selector(reloadThreads) forControlEvents:UIControlEventValueChanged];
        self.refreshControl = rc;
    }
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd target:self action:@selector(newThreadTap)];
    self.fab = [[ThemeManager shared] makeFABWithTitle:@"+" target:self action:@selector(newThreadTap)];
    [self.tableView addSubview:self.fab];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(applyTheme) name:MICThemeDidChangeNotification object:nil];
    [self applyTheme];
    [self reloadThreads];
}
- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }
- (void)applyTheme {
    ThemeManager *tm = [ThemeManager shared];
    [tm applyToTableView:self.tableView];
    [tm layoutFAB:self.fab inTableView:self.tableView];
}
- (void)viewDidLayoutSubviews { [super viewDidLayoutSubviews]; [[ThemeManager shared] layoutFAB:self.fab inTableView:self.tableView]; }
- (void)scrollViewDidScroll:(UIScrollView *)scrollView { [[ThemeManager shared] layoutFAB:self.fab inTableView:self.tableView]; }
- (void)reloadThreads { [self loadFromStart:0]; }

- (void)loadFromStart:(NSInteger)start {
    [[ApiService sharedService] getThreadsForBoard:self.board.boardId start:start completion:^(NSArray *threads, NSString *errorMessage) {
        if ([self respondsToSelector:@selector(refreshControl)] && self.refreshControl) [self.refreshControl endRefreshing];
        if (errorMessage) { [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:errorMessage delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show]; return; }
        if (start == 0) [self.threads removeAllObjects];
        [self.threads addObjectsFromArray:threads];
        self.hasMore = (threads.count >= 20);
        [self.tableView reloadData];
    }];
}

- (void)newThreadTap {
    if (![[ApiService sharedService] isLoggedIn]) {
        [[[UIAlertView alloc] initWithTitle:@"Вход" message:@"Войдите во вкладке Профиль, чтобы создать тему" delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
        return;
    }
    MICNewThreadVC *vc = [[MICNewThreadVC alloc] init];
    vc.boardId = self.board.boardId;
    __weak typeof(self) weakSelf = self;
    vc.onCreated = ^{ [weakSelf reloadThreads]; };
    UINavigationController *nav = [[UINavigationController alloc] initWithRootViewController:vc];
    [[ThemeManager shared] applyToNavigationController:nav];
    [self presentViewController:nav animated:YES completion:nil];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return self.threads.count + (self.hasMore ? 1 : 0); }
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= (NSInteger)self.threads.count) return 48.0;
    return [ThemeManager shared].betaDesignEnabled ? 82.0 : 62.0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    ThemeManager *tm = [ThemeManager shared];
    if (indexPath.row >= (NSInteger)self.threads.count) {
        static NSString *moreId = @"MoreCell";
        UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:moreId];
        if (!cell) { cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:moreId]; cell.textLabel.textAlignment = NSTextAlignmentCenter; }
        cell.backgroundColor = [tm cellBackgroundColor];
        cell.textLabel.textColor = [tm accentColor];
        cell.textLabel.text = @"Загрузить ещё...";
        return cell;
    }
    static NSString *cellId = @"ThreadCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellId];
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
        cell.textLabel.font = [UIFont systemFontOfSize:15];
        cell.textLabel.numberOfLines = 2;
        cell.detailTextLabel.font = [UIFont systemFontOfSize:12];
    }
    MICThread *t = self.threads[indexPath.row];
    NSString *subj = t.isLocked ? [NSString stringWithFormat:@"[Закрыто] %@", t.subject] : t.subject;
    NSString *sub = [NSString stringWithFormat:@"%@ • %@", t.starterName ?: @"", [ApiService formatDate:t.lastPostTime]];
    [tm configureMD3Cell:cell title:subj subtitle:sub badge:[NSString stringWithFormat:@"%ld", (long)t.replies]];
    if (!tm.betaDesignEnabled) {
        cell.textLabel.textColor = [tm textColor];
        cell.detailTextLabel.textColor = [tm secondaryTextColor];
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.row >= (NSInteger)self.threads.count) { [self loadFromStart:self.threads.count]; return; }
    MessagesViewController *vc = [[MessagesViewController alloc] initWithThread:self.threads[indexPath.row]];
    [self.navigationController pushViewController:vc animated:YES];
}

@end