#import "BoardsViewController.h"
#import "ApiService.h"
#import "Models.h"
#import "ThreadsViewController.h"
#import "ThemeManager.h"

@interface BoardsViewController ()
@property (strong, nonatomic) NSArray *sections;
@end

@implementation BoardsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"Форум";
    if ([self respondsToSelector:@selector(setEdgesForExtendedLayout:)]) {
        self.edgesForExtendedLayout = UIRectEdgeNone;
    }
    if (NSClassFromString(@"UIRefreshControl")) {
        UIRefreshControl *rc = [[UIRefreshControl alloc] init];
        [rc addTarget:self action:@selector(loadBoards) forControlEvents:UIControlEventValueChanged];
        self.refreshControl = rc;
    }
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemRefresh target:self action:@selector(loadBoards)];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(applyTheme) name:MICThemeDidChangeNotification object:nil];
    [self applyTheme];
    [self loadBoards];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)applyTheme {
    [[ThemeManager shared] applyToTableView:self.tableView];
}

- (void)loadBoards {
    [[ApiService sharedService] getBoardsWithCompletion:^(NSArray *boards, NSString *errorMessage) {
        if ([self respondsToSelector:@selector(refreshControl)] && self.refreshControl) {
            [self.refreshControl endRefreshing];
        }
        if (errorMessage) {
            [[[UIAlertView alloc] initWithTitle:@"Ошибка" message:errorMessage delegate:nil cancelButtonTitle:@"ОК" otherButtonTitles:nil] show];
            return;
        }
        NSMutableArray *order = [NSMutableArray array];
        NSMutableDictionary *grouped = [NSMutableDictionary dictionary];
        for (MICBoard *b in boards) {
            NSString *cat = b.categoryName.length > 0 ? b.categoryName : @"Разделы";
            if (!grouped[cat]) {
                grouped[cat] = [NSMutableArray array];
                [order addObject:cat];
            }
            [grouped[cat] addObject:b];
        }
        NSMutableArray *sec = [NSMutableArray array];
        for (NSString *cat in order) {
            [sec addObject:@{@"title": cat, @"items": grouped[cat]}];
        }
        self.sections = sec;
        [self.tableView reloadData];
    }];
}

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.sections.count;
}

- (NSString *)tableView:(UITableView *)tableView titleForHeaderInSection:(NSInteger)section {
    return self.sections[section][@"title"];
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return [self.sections[section][@"items"] count];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellId = @"BoardCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellId];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleSubtitle reuseIdentifier:cellId];
        cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    }
    ThemeManager *tm = [ThemeManager shared];
    cell.backgroundColor = [tm cellBackgroundColor];
    cell.textLabel.textColor = [tm textColor];
    cell.detailTextLabel.textColor = [tm secondaryTextColor];

    MICBoard *b = self.sections[indexPath.section][@"items"][indexPath.row];
    cell.textLabel.text = b.name;
    cell.detailTextLabel.text = [NSString stringWithFormat:@"Тем: %ld | Сообщ: %ld", (long)b.threads, (long)b.posts];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    MICBoard *b = self.sections[indexPath.section][@"items"][indexPath.row];
    ThreadsViewController *vc = [[ThreadsViewController alloc] initWithBoard:b];
    [self.navigationController pushViewController:vc animated:YES];
}

@end