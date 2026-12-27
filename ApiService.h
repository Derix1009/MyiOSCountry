#import <Foundation/Foundation.h>
#import "Models.h"

extern NSString *const MICBaseUrlPrimary;
extern NSString *const MICBaseUrlSecondary;

@interface ApiService : NSObject

+ (instancetype)sharedService;

@property (copy, nonatomic) NSString *baseUrl;
@property (copy, nonatomic, readonly) NSString *sessionId;
@property (copy, nonatomic, readonly) NSString *savedUsername;
@property (assign, nonatomic, readonly) BOOL isLoggedIn;

- (void)logout;

- (void)loginWithUsername:(NSString *)username
                 password:(NSString *)password
               completion:(void (^)(BOOL success, NSString *errorMessage))completion;

- (void)getBoardsWithCompletion:(void (^)(NSArray *boards, NSString *errorMessage))completion;

- (void)getThreadsForBoard:(NSString *)boardId
                     start:(NSInteger)start
                completion:(void (^)(NSArray *threads, NSString *errorMessage))completion;

- (void)getMessagesForThread:(NSString *)threadId
                       start:(NSInteger)start
                  completion:(void (^)(MICMessagePage *page, NSString *errorMessage))completion;

- (void)createMessageInThread:(NSString *)threadId
                      subject:(NSString *)subject
                      message:(NSString *)message
                   completion:(void (^)(BOOL success, NSString *errorMessage))completion;

- (void)createThreadInBoard:(NSString *)boardId
                    subject:(NSString *)subject
                    message:(NSString *)message
                 completion:(void (^)(NSString *threadId, NSString *errorMessage))completion;

- (void)getProfileForUsername:(NSString *)username
                   completion:(void (^)(MICProfile *profile, NSString *errorMessage))completion;

- (void)getImDialogsWithCompletion:(void (^)(NSArray *dialogs, NSString *errorMessage))completion;

- (void)getImConversationWithUser:(NSString *)withUser
                            start:(NSInteger)start
                            limit:(NSInteger)limit
                       completion:(void (^)(NSArray *messages, NSInteger total, NSString *errorMessage))completion;

- (void)sendImToUser:(NSString *)toUser
             subject:(NSString *)subject
             message:(NSString *)message
          completion:(void (^)(BOOL success, NSString *errorMessage))completion;

+ (NSString *)formatDate:(NSDate *)date;

@end