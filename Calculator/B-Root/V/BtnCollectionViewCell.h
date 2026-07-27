//
//  BtnCollectionViewCell.h
//  Calculator
//
//  Created by 秋雨梧桐叶落莳 on 2026/7/24.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface BtnCollectionViewCell : UICollectionViewCell
- (void)configWithText:(NSString *)text isGray:(BOOL)isGray isOrange:(BOOL)isOrange;
- (void)tapped;
@end

NS_ASSUME_NONNULL_END
