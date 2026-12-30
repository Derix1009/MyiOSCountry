#import <UIKit/UIKit.h>

@interface MICSmileys : NSObject
+ (NSArray *)smileyCodes;
+ (UIImage *)imageForSmileyCode:(NSString *)code;
+ (NSAttributedString *)attributedStringForBBCode:(NSString *)text font:(UIFont *)font textColor:(UIColor *)color;
@end