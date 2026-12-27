#import <UIKit/UIKit.h>
#import "Models.h"

@interface MessagesViewController : UITableViewController
- (instancetype)initWithThread:(MICThread *)thread;
@end