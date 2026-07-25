//
//  RootView.h
//  Calculator
//
//  Created by 秋雨梧桐叶落莳 on 2026/7/23.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface RootView : UIView
@property (nonatomic, strong) UICollectionView *collectionView;
- (void)configWithAnswer:(NSString *)answer;
- (void)clearInput;
- (void)upLoad:(NSString *)answer;
@end

NS_ASSUME_NONNULL_END
