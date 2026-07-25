//
//  CalculatorEngine.h
//  Calculator
//
//  Created by 秋雨梧桐叶落莳 on 2026/7/24.
//

#import <Foundation/Foundation.h>
#import "Parser.h"

NS_ASSUME_NONNULL_BEGIN

@interface CalculatorEngine : NSObject
- (NSString *)input:(NSString *)input;
@property (nonatomic, copy) void(^upLoad)(NSString *str);
@property (nonatomic, copy) void(^clear)(void);
@end

NS_ASSUME_NONNULL_END
