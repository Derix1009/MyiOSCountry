#import "ThreadsViewController.h"
#import "ApiService.h"
#import "MessagesViewController.h"
#import "ThemeManager.h"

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
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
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
    self.bodyView.layer.borderColor = [tm secondaryTextColor].CGColor;
    self.bodyView.layer.borderWidth = 1.0;
    [self.view addSubview:self.bodyView];
}
- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    CGFloat top = 10, bottom = 10, left = 10, right = 10;
    UIEdgeInsets ins = UIEdgeInsetsZero;
    SEL saSel = NSSelectorFromString(@"safeAreaInsets");
    if ([self.view respondsToSelector:saSel]) {
        NSMethodSignature *sig = [self.view methodSignatureForSelector:saSel];
        NSInvocation *inv = [NSInvocation invocationWithMethodSignature:sig];
        [inv setSelector:saSel];
        [inv setTarget:self.view];
        [inv invoke];
        [inv getReturnValue:&ins];
    }
    top += ins.top; bottom += ins.bottom; left += ins.left; right += ins.right;
    CGFloat w = self.view.bounds.size.width - left - right;
    CGFloat maxH = self.view.bounds.size.height - top - bottom - 54;
    CGFloat bodyH = MIN(150.0, MAX(90.0, maxH));
    self.subjectField.frame = CGRectMake(left, top, w, 34);
    self.bodyView.frame = CGRectMake(left, top + 42, w, bodyH);
}
- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [self.bodyView becomeFirstResponder];
    return YES;
}
- (void)cancelTap {
    [self dismissViewControllerAnimated:YES completion:nil];
}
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
        if (errorMessage) {
            [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:errorMessage delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
            return;
        }
        if (self.onCreated) self.onCreated();
        [self dismissViewControllerAnimated:YES completion:nil];
    }];
}
@end

@interface ThreadsViewController ()
@property (strong, nonatomic) MICBoard *board;
@property (strong, nonatomic) NSMutableArray *threads;
@property (assign, nonatomic) BOOL hasMore;
@end

@implementation ThreadsViewController

- (instancetype)initWithBoard:(MICBoard *)board {
    self = [super initWithStyle:UITableViewStylePlain];
    if (self) {
        _board = board;
        _threads = [NSMutableArray array];
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = self.board.name;
    self.tableView.rowHeight = 62.0;
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    if (NSClassFromString(@"UIRefreshControl")) {
        UIRefreshControl *rc = [[UIRefreshControl alloc] init];
        [rc addTarget:self action:@selector(reloadThreads) forControlEvents:UIControlEventValueChanged];
        self.refreshControl = rc;
    }
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemAdd target:self action:@selector(newThreadTap)];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(applyTheme) name:MICThemeDidChangeNotification object:nil];
    [self applyTheme];
    [self reloadThreads];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)applyTheme {
    [[ThemeManager shared] applyToTableView:self.tableView];
}

- (void)reloadThreads {
    [self loadFromStart:0];
}

- (void)loadFromStart:(NSInteger)start {
    [[ApiService sharedService] getThreadsForBoard:self.board.boardId start:start completion:^(NSArray *threads, NSString *errorMessage) {
        if ([self respondsToSelector:@selector(refreshControl)] && self.refreshControl) {
            [self.refreshControl endRefreshing];
        }
        if (errorMessage) {
            [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:errorMessage delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
            return;
        }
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

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.threads.count + (self.hasMore ? 1 : 0);
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return (indexPath.row >= (NSInteger)self.threads.count) ? 46.0 : 62.0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    ThemeManager *tm = [ThemeManager shared];
    if (indexPath.row >= (NSInteger)self.threads.count) {
        static NSString *moreId = @"MoreCell";
        UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:moreId];
        if (!cell) {
            cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:moreId];
            cell.textLabel.textAlignment = NSTextAlignmentCenter;
        }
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
    cell.backgroundColor = [tm cellBackgroundColor];
    cell.textLabel.textColor = [tm textColor];
    cell.detailTextLabel.textColor = [tm secondaryTextColor];

    MICThread *t = self.threads[indexPath.row];
    cell.textLabel.text = t.isLocked ? [NSString stringWithFormat:@"[Закрыто] %@", t.subject] : t.subject;
    cell.detailTextLabel.text = [NSString stringWithFormat:@"%@ | Ответов: %ld | %@", t.starterName ?: @"", (long)t.replies, [ApiService formatDate:t.lastPostTime]];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (indexPath.row >= (NSInteger)self.threads.count) {
        [self loadFromStart:self.threads.count];
        return;
    }
    MICThread *t = self.threads[indexPath.row];
    MessagesViewController *vc = [[MessagesViewController alloc] initWithThread:t];
    [self.navigationController pushViewController:vc animated:YES];
}

@end