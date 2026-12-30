#import "MICSmileys.h"

@implementation MICSmileys

+ (NSArray *)smileyCodes {
    return @[@":)", @";)", @":D", @";D", @">:(", @":(", @":o", @"8)", @"???", @"::)", @":P", @":-[", @":-X", @":-/", @":-*", @":'("];
}

+ (UIImage *)drawSmileyIndex:(NSInteger)idx {
    static NSMutableDictionary *cache = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{ cache = [NSMutableDictionary dictionary]; });
    UIImage *cached = cache[@(idx)];
    if (cached) return cached;

    CGFloat s = 18.0;
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(s, s), NO, 0.0);
    CGContextRef ctx = UIGraphicsGetCurrentContext();

    UIColor *faceCol = [UIColor colorWithRed:1.0 green:0.84 blue:0.15 alpha:1.0];
    if (idx == 4) faceCol = [UIColor colorWithRed:1.0 green:0.55 blue:0.25 alpha:1.0];
    if (idx == 11) faceCol = [UIColor colorWithRed:1.0 green:0.68 blue:0.55 alpha:1.0];

    [faceCol setFill];
    [[UIColor colorWithRed:0.35 green:0.25 blue:0.05 alpha:1.0] setStroke];
    UIBezierPath *circle = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(1, 1, s - 2, s - 2)];
    circle.lineWidth = 1.1;
    [circle fill];
    [circle stroke];

    [[UIColor blackColor] setFill];
    [[UIColor blackColor] setStroke];

    if (idx == 7) {
        [[UIBezierPath bezierPathWithRect:CGRectMake(3.5, 5.5, 4.5, 3)] fill];
        [[UIBezierPath bezierPathWithRect:CGRectMake(10, 5.5, 4.5, 3)] fill];
        [[UIBezierPath bezierPathWithRect:CGRectMake(7.5, 6.2, 3, 1.2)] fill];
    } else if (idx == 1 || idx == 3) {
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(4.8, 5.5, 2.2, 2.4)] fill];
        UIBezierPath *w = [UIBezierPath bezierPath];
        [w moveToPoint:CGPointMake(10.5, 6.8)]; [w addLineToPoint:CGPointMake(13.2, 6.8)];
        w.lineWidth = 1.3; [w stroke];
    } else if (idx == 9) {
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(4.5, 5, 3, 3.2)] stroke];
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(10.5, 5, 3, 3.2)] stroke];
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(5.5, 5.1, 1.2, 1.2)] fill];
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(11.5, 5.1, 1.2, 1.2)] fill];
    } else {
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(4.8, 5.5, 2.2, 2.4)] fill];
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(11.0, 5.5, 2.2, 2.4)] fill];
    }

    if (idx == 4) {
        UIBezierPath *b = [UIBezierPath bezierPath];
        [b moveToPoint:CGPointMake(4, 4.5)]; [b addLineToPoint:CGPointMake(7.5, 5.8)];
        [b moveToPoint:CGPointMake(14, 4.5)]; [b addLineToPoint:CGPointMake(10.5, 5.8)];
        b.lineWidth = 1.1; [b stroke];
    }

    UIBezierPath *m = [UIBezierPath bezierPath];
    m.lineWidth = 1.2;
    if (idx == 0 || idx == 1 || idx == 7 || idx == 11) {
        [m moveToPoint:CGPointMake(5, 11.5)];
        [m addQuadCurveToPoint:CGPointMake(13, 11.5) controlPoint:CGPointMake(9, 15.2)];
        [m stroke];
    } else if (idx == 2 || idx == 3) {
        [m moveToPoint:CGPointMake(4.5, 10.5)];
        [m addLineToPoint:CGPointMake(13.5, 10.5)];
        [m addQuadCurveToPoint:CGPointMake(4.5, 10.5) controlPoint:CGPointMake(9, 16)];
        [[UIColor whiteColor] setFill];
        [m fill]; [m stroke];
    } else if (idx == 4 || idx == 5 || idx == 15) {
        [m moveToPoint:CGPointMake(5.5, 13.5)];
        [m addQuadCurveToPoint:CGPointMake(12.5, 13.5) controlPoint:CGPointMake(9, 10.2)];
        [m stroke];
        if (idx == 15) {
            [[UIColor colorWithRed:0.2 green:0.7 blue:1.0 alpha:1.0] setFill];
            [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(12, 8.5, 2.2, 3.2)] fill];
        }
    } else if (idx == 6) {
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(7.2, 10.5, 3.6, 3.8)] fill];
    } else if (idx == 10) {
        [m moveToPoint:CGPointMake(5, 11)]; [m addLineToPoint:CGPointMake(13, 11)]; [m stroke];
        [[UIColor colorWithRed:0.95 green:0.35 blue:0.45 alpha:1.0] setFill];
        [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(7.5, 11, 3, 4) cornerRadius:1.2] fill];
    } else if (idx == 14) {
        [[UIColor redColor] setFill];
        [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(7.5, 11.2, 3, 2.6)] fill];
    } else {
        [m moveToPoint:CGPointMake(6, 12.2)]; [m addLineToPoint:CGPointMake(12, 12.2)]; [m stroke];
        if (idx == 12) {
            [m moveToPoint:CGPointMake(7.5, 10.8)]; [m addLineToPoint:CGPointMake(10.5, 13.6)];
            [m moveToPoint:CGPointMake(10.5, 10.8)]; [m addLineToPoint:CGPointMake(7.5, 13.6)];
            [m stroke];
        }
    }
    (void)ctx;
    UIImage *img = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    if (img) cache[@(idx)] = img;
    return img;
}

+ (UIImage *)imageForSmileyCode:(NSString *)code {
    NSInteger idx = [[self smileyCodes] indexOfObject:code];
    if (idx == NSNotFound) return nil;
    return [self drawSmileyIndex:idx];
}

+ (NSAttributedString *)attributedStringForBBCode:(NSString *)text font:(UIFont *)font textColor:(UIColor *)color {
    NSString *src = text ?: @"";
    UIFont *baseFont = font ?: [UIFont systemFontOfSize:14];
    UIColor *baseColor = color ?: [UIColor blackColor];

    NSMutableString *clean = [src mutableCopy];
    [clean replaceOccurrencesOfString:@"[quote]" withString:@"\n«" options:NSCaseInsensitiveSearch range:NSMakeRange(0, clean.length)];
    [clean replaceOccurrencesOfString:@"[/quote]" withString:@"»\n" options:NSCaseInsensitiveSearch range:NSMakeRange(0, clean.length)];

    NSMutableAttributedString *attr = [[NSMutableAttributedString alloc] initWithString:clean attributes:@{
        NSFontAttributeName: baseFont,
        NSForegroundColorAttributeName: baseColor
    }];

    NSArray *tagStyles = @[
        @[@"\\[b\\](.*?)\\[/b\\]", @"bold"],
        @[@"\\[i\\](.*?)\\[/i\\]", @"italic"],
        @[@"\\[u\\](.*?)\\[/u\\]", @"underline"],
        @[@"\\[s\\](.*?)\\[/s\\]", @"strike"]
    ];

    for (NSArray *pair in tagStyles) {
        NSRegularExpression *re = [NSRegularExpression regularExpressionWithPattern:pair[0] options:NSRegularExpressionCaseInsensitive | NSRegularExpressionDotMatchesLineSeparators error:nil];
        NSString *kind = pair[1];
        NSTextCheckingResult *m = nil;
        while ((m = [re firstMatchInString:attr.string options:0 range:NSMakeRange(0, attr.length)]) != nil) {
            NSRange fullR = m.range;
            NSRange innerR = [m rangeAtIndex:1];
            NSString *inner = [attr.string substringWithRange:innerR];
            NSMutableDictionary *attrs = [NSMutableDictionary dictionaryWithDictionary:@{NSFontAttributeName: baseFont, NSForegroundColorAttributeName: baseColor}];
            if ([kind isEqualToString:@"bold"]) attrs[NSFontAttributeName] = [UIFont boldSystemFontOfSize:baseFont.pointSize];
            else if ([kind isEqualToString:@"italic"]) attrs[NSFontAttributeName] = [UIFont italicSystemFontOfSize:baseFont.pointSize];
            else if ([kind isEqualToString:@"underline"]) attrs[NSUnderlineStyleAttributeName] = @(NSUnderlineStyleSingle);
            else if ([kind isEqualToString:@"strike"]) attrs[NSStrikethroughStyleAttributeName] = @(NSUnderlineStyleSingle);
            NSAttributedString *rep = [[NSAttributedString alloc] initWithString:inner attributes:attrs];
            [attr replaceCharactersInRange:fullR withAttributedString:rep];
        }
    }

    NSRegularExpression *stripRe = [NSRegularExpression regularExpressionWithPattern:@"\\[(/?)(url|img|code|color|size|center|left|right)[^\\]]*\\]" options:NSRegularExpressionCaseInsensitive error:nil];
    NSTextCheckingResult *sm = nil;
    while ((sm = [stripRe firstMatchInString:attr.string options:0 range:NSMakeRange(0, attr.length)]) != nil) {
        [attr replaceCharactersInRange:sm.range withString:@""];
    }

    Class attachCls = NSClassFromString(@"NSTextAttachment");
    if (attachCls) {
        NSArray *codes = [self smileyCodes];
        for (NSString *code in codes) {
            UIImage *img = [self imageForSmileyCode:code];
            if (!img) continue;
            NSRange r;
            while ((r = [attr.string rangeOfString:code]).location != NSNotFound) {
                NSTextAttachment *att = [[attachCls alloc] init];
                att.image = img;
                att.bounds = CGRectMake(0, -3, 16, 16);
                NSAttributedString *imgAttr = [NSAttributedString attributedStringWithAttachment:att];
                [attr replaceCharactersInRange:r withAttributedString:imgAttr];
            }
        }
    }
    return attr;
}

@end