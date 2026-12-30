#import "MICBBCodeToolbar.h"
#import "MICSmileys.h"

@interface MICBBCodeToolbar ()
@property (weak, nonatomic) UITextView *targetTextView;
@property (weak, nonatomic) UIView *hostView;
@property (strong, nonatomic) UIView *smileyPanel;
@end

@implementation MICBBCodeToolbar

+ (instancetype)toolbarForTextView:(UITextView *)textView parentView:(UIView *)parentView {
    MICBBCodeToolbar *tb = [[MICBBCodeToolbar alloc] initWithFrame:CGRectMake(0, 0, 320, 40)];
    tb.targetTextView = textView;
    tb.hostView = parentView;
    [tb setupUI];
    return tb;
}

- (void)setupUI {
    self.backgroundColor = [UIColor colorWithWhite:0.92 alpha:1.0];
    UIScrollView *sv = [[UIScrollView alloc] initWithFrame:self.bounds];
    sv.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    sv.showsHorizontalScrollIndicator = NO;
    [self addSubview:sv];

    NSArray *items = @[@"B", @"I", @"U", @"S", @"Цитата", @"URL", @"☺", @"Готово"];
    CGFloat x = 6;
    for (NSInteger i = 0; i < (NSInteger)items.count; i++) {
        NSString *t = items[i];
        CGFloat w = (t.length > 2) ? 62 : 34;
        UIButton *btn = [UIButton buttonWithType:UIButtonTypeRoundedRect];
        btn.frame = CGRectMake(x, 5, w, 30);
        [btn setTitle:t forState:UIControlStateNormal];
        btn.tag = i;
        [btn addTarget:self action:@selector(btnTap:) forControlEvents:UIControlEventTouchUpInside];
        [sv addSubview:btn];
        x += w + 6;
    }
    sv.contentSize = CGSizeMake(x, 40);
}

- (void)insertText:(NSString *)str {
    UITextView *tv = self.targetTextView;
    if (!tv) return;
    NSRange r = tv.selectedRange;
    NSMutableString *m = [tv.text mutableCopy] ?: [NSMutableString string];
    if (r.location <= m.length) {
        [m insertString:str atIndex:r.location];
        tv.text = m;
        tv.selectedRange = NSMakeRange(r.location + str.length, 0);
    } else {
        tv.text = [m stringByAppendingString:str];
    }
}

- (void)btnTap:(UIButton *)sender {
    switch (sender.tag) {
        case 0: [self insertText:@"[b][/b]"]; break;
        case 1: [self insertText:@"[i][/i]"]; break;
        case 2: [self insertText:@"[u][/u]"]; break;
        case 3: [self insertText:@"[s][/s]"]; break;
        case 4: [self insertText:@"[quote][/quote]"]; break;
        case 5: [self insertText:@"[url=][/url]"]; break;
        case 6: [self toggleSmileys]; break;
        case 7: [self.targetTextView resignFirstResponder]; break;
    }
}

- (void)toggleSmileys {
    if (self.smileyPanel && self.smileyPanel.superview) {
        [self.smileyPanel removeFromSuperview];
        return;
    }
    UIView *host = self.hostView;
    if (!host) return;
    CGFloat pw = MIN(300, host.bounds.size.width - 20);
    UIView *panel = [[UIView alloc] initWithFrame:CGRectMake((host.bounds.size.width - pw) / 2.0, 54, pw, 120)];
    panel.backgroundColor = [UIColor colorWithWhite:0.96 alpha:0.98];
    panel.layer.cornerRadius = 12;
    panel.layer.borderColor = [UIColor lightGrayColor].CGColor;
    panel.layer.borderWidth = 1.0;

    NSArray *codes = [MICSmileys smileyCodes];
    CGFloat colW = pw / 8.0;
    for (NSInteger i = 0; i < (NSInteger)codes.count; i++) {
        NSInteger row = i / 8, col = i % 8;
        UIButton *b = [UIButton buttonWithType:UIButtonTypeCustom];
        b.frame = CGRectMake(col * colW + 4, row * 48 + 12, colW - 8, 36);
        [b setImage:[MICSmileys imageForSmileyCode:codes[i]] forState:UIControlStateNormal];
        b.tag = i;
        [b addTarget:self action:@selector(smileyTap:) forControlEvents:UIControlEventTouchUpInside];
        [panel addSubview:b];
    }
    self.smileyPanel = panel;
    [host addSubview:panel];
}

- (void)smileyTap:(UIButton *)sender {
    NSArray *codes = [MICSmileys smileyCodes];
    if (sender.tag >= 0 && sender.tag < (NSInteger)codes.count) {
        [self insertText:[NSString stringWithFormat:@" %@ ", codes[sender.tag]]];
    }
    [self.smileyPanel removeFromSuperview];
}

@end