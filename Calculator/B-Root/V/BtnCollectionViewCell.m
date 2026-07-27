//
//  BtnCollectionViewCell.m
//  Calculator
//
//  Created by 秋雨梧桐叶落莳 on 2026/7/24.
//

#import "BtnCollectionViewCell.h"
#import <Masonry/Masonry.h>

@interface BtnCollectionViewCell ()
@property (nonatomic, strong) UILabel *label;
@property (nonatomic, strong) UIImageView *img;
@property (nonatomic, strong) UIView *overLay;
@end

@implementation BtnCollectionViewCell

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    self.clipsToBounds = YES;
    self.layer.cornerRadius = 40;
    self.backgroundView = nil;
    
    self.backgroundColor = [UIColor colorWithRed:48/255.0 green:48/255.0 blue:48/255.0 alpha:1];
    
    self.label = [[UILabel alloc] init];
    self.label.textColor = [UIColor whiteColor];
    self.label.font = [UIFont systemFontOfSize:36 weight:UIFontWeightRegular];
    self.label.textAlignment = NSTextAlignmentCenter;
    [self addSubview:self.label];
    [self.label mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    
    self.img = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"delete.left"]];
    self.img.userInteractionEnabled = YES;
    self.img.tintColor = [UIColor whiteColor];
    self.img.contentMode = UIViewContentModeScaleAspectFit;
    [self addSubview:self.img];
    [self.img mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.equalTo(self).offset(18);
        make.center.equalTo(self);
    }];
    
    self.overLay = [[UIView alloc] init];
    self.overLay.backgroundColor = [UIColor whiteColor];
    self.overLay.alpha = 0.4;
    self.overLay.hidden = YES;
    [self addSubview:self.overLay];
    [self.overLay mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
}

- (void)configWithText:(NSString *)text isGray:(BOOL)isGray isOrange:(BOOL)isOrange {
    if (isGray) {
        self.backgroundColor = [UIColor colorWithRed:105/255.0 green:105/255.0 blue:105/255.0 alpha:1];
    }
    if (isOrange) {
        self.backgroundColor = [UIColor colorWithRed:255/255.0 green:149/255.0 blue:0/255.0 alpha:1];
        self.label.font = [UIFont systemFontOfSize:50];
    } else {
        self.label.font = [UIFont systemFontOfSize:36 weight:UIFontWeightRegular];
    }
    self.label.text = text;
    if ([text isEqualToString:@"delete.left"]) {
        self.label.hidden = YES;
        self.img.hidden = NO;
    } else {
        self.label.hidden = NO;
        self.img.hidden = YES;
    }
}

- (void)tapped {
    [UIView animateWithDuration:0.2 animations:^{
            self.overLay.hidden = NO;
    }];
dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
    [UIView animateWithDuration:0.2 animations:^{
            self.overLay.hidden = YES;
    }];
});
}

@end
