//
//  RootView.m
//  Calculator
//
//  Created by 秋雨梧桐叶落莳 on 2026/7/23.
//

#import "RootView.h"
#import <Masonry/Masonry.h>

@interface RootView ()
@property (nonatomic, strong) UILabel *currStr;
@property (nonatomic, strong) UILabel *prevStr;

@property (nonatomic, strong) UIScrollView *scroll1;
@property (nonatomic, strong) UIScrollView *scroll2;
@end

@implementation RootView

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    [self setupSelf];
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
    layout.scrollDirection = UICollectionViewScrollDirectionVertical;
    layout.minimumLineSpacing = 8;
    layout.minimumInteritemSpacing = 8;
    layout.itemSize = CGSizeMake(84, 84);
    self.collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
    self.collectionView.bounces = NO;
    self.collectionView.backgroundView = nil;
    self.collectionView.backgroundColor = [UIColor clearColor];
    [self addSubview:self.collectionView];
    [self.collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self).offset(330);
        make.left.equalTo(self).offset(12);
        make.right.equalTo(self).offset(-16);
        make.bottom.equalTo(self).offset(-16);
    }];
    
    self.scroll1 = [[UIScrollView alloc] init];
    self.scroll1.showsHorizontalScrollIndicator = NO;
    [self addSubview:self.scroll1];
    [self.scroll1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.left.equalTo(self.collectionView);
        make.bottom.equalTo(self.collectionView.mas_top).offset(-8);
        make.height.mas_equalTo(80);
    }];
    
    self.scroll2 = [[UIScrollView alloc] init];
    self.scroll2.showsHorizontalScrollIndicator = NO;
    [self addSubview:self.scroll2];
    [self.scroll2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.left.equalTo(self.collectionView);
        make.bottom.equalTo(self.scroll1.mas_top).offset(-6);
        make.height.mas_equalTo(60);
    }];
    
    self.currStr = [[UILabel alloc] init];
    self.currStr.textColor = [UIColor whiteColor];
    self.currStr.font = [UIFont systemFontOfSize:72 weight:UIFontWeightMedium];
    self.currStr.text = @"0";
    [self.scroll1 addSubview:self.currStr];
    
    self.prevStr = [[UILabel alloc] init];
    self.prevStr.textColor = [UIColor colorWithWhite:1 alpha:0.6];
    self.prevStr.font = [UIFont systemFontOfSize:32 weight:UIFontWeightMedium];
    [self.scroll2 addSubview:self.prevStr];
}

- (void)setupSelf {
    self.backgroundColor = [UIColor blackColor];
}

- (void)configWithAnswer:(NSString *)answer {
    self.currStr.text = answer;
    [self updateCurrtext];
    [self layoutDisplay];
    [self layout2];
}

- (void)clearInput {
    self.prevStr.text = @"";
}

- (void)updateCurrtext {
    NSString *answer = self.currStr.text;
    if (answer.length > 9) {
        self.currStr.font = [UIFont systemFontOfSize:50 weight:UIFontWeightMedium];
    } else if (answer.length > 6 && answer.length <= 9) {
        self.currStr.font = [UIFont systemFontOfSize:60 weight:UIFontWeightMedium];
    } else {
        self.currStr.font = [UIFont systemFontOfSize:72 weight:UIFontWeightMedium];
    }
}

- (void)upLoad:(NSString *)answer {
    self.prevStr.text = answer;
}

- (void)layoutDisplay {
    [self.currStr sizeToFit];
    CGFloat labelWidth = self.currStr.bounds.size.width;
    CGFloat labelHeight = self.scroll1.bounds.size.height;
    CGFloat contentWidth = MAX(labelWidth, self.scroll1.bounds.size.width);
    self.scroll1.contentSize = CGSizeMake(contentWidth, labelHeight);
    self.currStr.frame = CGRectMake(contentWidth - labelWidth, 0, labelWidth, labelHeight);
    CGFloat offsetX = MAX(0, contentWidth - self.scroll1.bounds.size.width);
    self.scroll1.contentOffset = CGPointMake(offsetX, 0);
}

- (void)layout2 {
    [self.prevStr sizeToFit];
    CGFloat labelWidth = self.prevStr.bounds.size.width;
    CGFloat labelHeight = self.scroll2.bounds.size.height;
    CGFloat contentWidth = MAX(labelWidth, self.scroll2.bounds.size.width);
    self.scroll2.contentSize = CGSizeMake(contentWidth, labelHeight);
    self.prevStr.frame = CGRectMake(contentWidth - labelWidth, 0, labelWidth, labelHeight);
    CGFloat offsetX = MAX(0, contentWidth - self.scroll2.bounds.size.width);
    self.scroll2.contentOffset = CGPointMake(offsetX, 0);
}

@end
