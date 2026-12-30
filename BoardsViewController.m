#import "BoardsViewController.h"
#import "ApiService.h"
#import "Models.h"
#import "ThreadsViewController.h"
#import "MessagesViewController.h"
#import "ThemeManager.h"

@interface MICSearchResultsVC : UITableViewController
@property (strong, nonatomic) NSArray *threads;
@end

@implementation MICSearchResultsVC
- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Поиск";
    [[ThemeManager shared] applyToTableView:self.tableView];
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return self.threads.count; }
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath { return [ThemeManager shared].betaDesignEnabled ? 82.0 : 54.0; }
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    ThemeManager *tm = [ThemeManager shared];
    UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:nil];
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    MICThread *t = self.threads[indexPath.row];
    [tm configureMD3Cell:cell title:(t.subject ?: @"Тема") subtitle:[NSString stringWithFormat:@"%@ • %@", t.starterName ?: @"", [ApiService formatDate:t.lastPostTime]] badge:@"Тема"];
    if (!tm.betaDesignEnabled) {
        cell.textLabel.textColor = [tm textColor];
        cell.detailTextLabel.textColor = [tm secondaryTextColor];
    }
    return cell;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    MessagesViewController *vc = [[MessagesViewController alloc] initWithThread:self.threads[indexPath.row]];
    [self.navigationController pushViewController:vc animated:YES];
}
@end

@interface BoardsViewController () <UIAlertViewDelegate>
@property (strong, nonatomic) NSArray *sections;
@end

@implementation BoardsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Форум";
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) self.edgesForExtendedLayout = UIRectEdgeNone;
    if (NSClassFromString(@"UIRefreshControl")) {
        UIRefreshControl *rc = [[UIRefreshControl alloc] init];
        [rc addTarget:self action:@selector(loadBoards) forControlEvents:UIControlEventValueChanged];
        self.refreshControl = rc;
    }
    UIBarButtonItem *srch = [[UIBarButtonItem alloc] initWithTitle:@"Поиск" style:UIBarButtonItemStylePlain target:self action:@selector(searchTap)];
    UIBarButtonItem *ref = [[UIBarButtonItem alloc] initWithTitle:@"Обн." style:UIBarButtonItemStylePlain target:self action:@selector(loadBoards)];
    self.navigationItem.rightBarButtonItems = @[srch, ref];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(applyTheme) name:MICThemeDidChangeNotification object:nil];
    [self applyTheme];
    [self loadBoards];
}

- (void)dealloc { [[NSNotificationCenter defaultCenter] removeObserver:self]; }
- (void)applyTheme { [[ThemeManager shared] applyToTableView:self.tableView]; }

- (void)searchTap {
    UIAlertView *av = [[UIAlertView alloc] initWithTitle:@"Поиск по форуму" message:@"Введите запрос:" delegate:self cancelButtonTitle:@"Отмена" otherButtonTitles:@"Найти", nil];
    av.alertViewStyle = UIAlertViewStylePlainTextInput;
    [av show];
}

- (void)alertView:(UIAlertView *)alertView clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (buttonIndex == 1) {
        NSString *q = [alertView textFieldAtIndex:0].text ?: @"";
        if (q.length < 2) return;
        [[ApiService sharedService] searchThreadsWithQuery:q completion:^(NSArray *threads, NSString *err) {
            if (err) [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:err delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
            else {
                MICSearchResultsVC *vc = [[MICSearchResultsVC alloc] initWithStyle:UITableViewStylePlain];
                vc.threads = threads;
                [self.navigationController pushViewController:vc animated:YES];
            }
        }];
    }
}

- (void)loadBoards {
    [[ApiService sharedService] getBoardsWithCompletion:^(NSArray *boards, NSString *errorMessage) {
        if ([self respondsToSelector:@selector(refreshControl)] && self.refreshControl) [self.refreshControl endRefreshing];
        if (errorMessage) { [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:errorMessage delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show]; return; }
        NSMutableArray *order = [NSMutableArray array];
        NSMutableDictionary *grouped = [NSMutableDictionary dictionary];
        for (MICBoard *b in boards) {
            NSString *cat = b.categoryName.length > 0 ? b.categoryName : @"Разделы";
            if (!grouped[cat]) { grouped[cat] = [NSMutableArray array]; [order addObject:cat]; }
            [grouped[cat] addObject:b];
        }
        NSMutableArray *sec = [NSMutableArray array];
        for (NSString *cat in order) [sec addObject:@{@"title": cat, @"items": grouped[cat]}];
        self.sections = sec;
        [self.tableView reloadData];
    }];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView { return self.sections.count; }
- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section { return self.sections[section][@"title"]; }
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section { return [self.sections[section][@"items"] count]; }
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath { return [ThemeManager shared].betaDesignEnabled ? 82.0 : 54.0; }

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellId = @"BoardCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellId];
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    }
    ThemeManager *tm = [ThemeManager shared];
    MICBoard *b = self.sections[indexPath.section][@"items"][indexPath.row];
    [tm configureMD3Cell:cell title:b.name subtitle:[NSString stringWithFormat:@"Тем: %ld | Сообщений: %ld", (long)b.threads, (long)b.posts] badge:[NSString stringWithFormat:@"%ld", (long)b.posts]];
    if (!tm.betaDesignEnabled) {
        cell.textLabel.textColor = [tm textColor];
        cell.detailTextLabel.textColor = [tm secondaryTextColor];
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    MICBoard *b = self.sections[indexPath.section][@"items"][indexPath.row];
    ThreadsViewController *vc = [[ThreadsViewController alloc] initWithBoard:b];
    [self.navigationController pushViewController:vc animated:YES];
}

@end