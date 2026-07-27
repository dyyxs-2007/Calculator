//
//  Parser.m
//  Calculator
//
//  Created by 秋雨梧桐叶落莳 on 2026/7/24.
//

#import "Parser.h"

@implementation Parser

- (NSString *)outPutWithInput:(NSArray *)outPut {
    double result = [self meddleToBehind:[self formateNegative:outPut]];
    NSLog(@"%lf", result);
    if (result == 0) {
        return @"0";
    }
    if (result == INFINITY || result == -INFINITY) {
        return @"未定义";
    }
    if ([@"nan" isEqualToString:[NSString stringWithFormat:@"%g", result]]) {
        return @"错误";
    }
    return [NSString stringWithFormat:@"%g", result];
}

- (NSArray *)formateNegative:(NSArray *)input {
    NSMutableArray *token = [input mutableCopy];
    for (int i = 0; i < token.count; i++) {
        NSString *str = token[i];
        if (i == 0) {
            if ([str isEqualToString:@"-"]) {
                token[i] = @"_";
            }
            continue;
        }
        NSString *prev = token[i - 1];
        if ([str isEqualToString:@"-"] && ( [prev isEqualToString:@"+"] || [prev isEqualToString:@"-"] || [prev isEqualToString:@"×"] || [prev isEqualToString:@"÷"] || [prev isEqualToString:@"("])) {
            token[i] = @"_";
        }
    }
    return token;
}

- (double)meddleToBehind:(NSArray *)input {
    NSMutableArray *output = [NSMutableArray array];
    NSMutableArray *stack = [NSMutableArray array];
    
    for (NSString *token in input) {
        if ([self isNumber:token]) {
            [output addObject:token];
            continue;
        }
        if ([token isEqualToString:@"("]) {
            [stack addObject:token];
            continue;
        }
        if ([token isEqualToString:@")"]) {
            NSString *item = stack.lastObject;
            while (![item isEqualToString:@"("]) {
                [stack removeLastObject];
                [output addObject:item];
                item = stack.lastObject;
            }
            [stack removeLastObject];
            continue;
        }
        NSString *last = stack.lastObject;
        if ([last isEqualToString:@"("]) {
            [stack addObject:token];
            continue;
        }
        if (stack.count == 0) {
            [stack addObject:token];
            continue;
        }
        NSInteger myself = [self numberOfOperator:token];
        NSInteger your = [self numberOfOperator:last];
        if (myself > your) {
            [stack addObject:token];
        } else {
            while (stack.count > 0 && myself <= your) {
                [output addObject:stack.lastObject];
                [stack removeLastObject];
                NSString *la = stack.lastObject;
                if ([la isEqualToString:@"("]) {
                    break;
                }
                your = [self numberOfOperator:la];
            }
            [stack addObject:token];
        }
    }
    while (stack.count > 0) {
        [output addObject:stack.lastObject];
        [stack removeLastObject];
    }
    return [self answerFromFix:output];
}


- (BOOL)isNumber:(NSString *)str {
    if ([str isEqualToString:@"+"] || [str isEqualToString:@"-"] || [str isEqualToString:@"×"] || [str isEqualToString:@"÷"] || [str isEqualToString:@"("] || [str isEqualToString:@")"] || [str isEqualToString:@"_"]) {
        return NO;
    }
    return YES;
}

- (NSInteger)numberOfOperator:(NSString *)operator {
    if ([operator isEqualToString:@"+"] || [operator isEqualToString:@"-"]) {
        return 1;
    }
    if ([operator isEqualToString:@"×"] || [operator isEqualToString:@"÷"]) {
        return 2;
    }
    if ([operator isEqualToString:@"_"]) {
        return 3;
    }
    return 0;
}


- (double)answerFromFix:(NSArray *)input {
    NSMutableArray *stack = [NSMutableArray array];
    for (NSString *str in input) {
        if ([self isNumber:str]) {
            CGFloat number = [str doubleValue];
            [stack addObject:@(number)];
            continue;
        }
        double result = [stack.lastObject doubleValue];
        [stack removeLastObject];
        if ([str isEqualToString:@"+"]) {
            result += [stack.lastObject doubleValue];
        } else if ([str isEqualToString:@"-"]) {
            result = [stack.lastObject doubleValue] - result;
        } else if ([str isEqualToString:@"×"]) {
            result *= [stack.lastObject doubleValue];
        } else if ([str isEqualToString:@"÷"]) {
            result = [stack.lastObject doubleValue] / result;
        } else {
            result = -1 * result;
            [stack addObject:@(result)];
            continue;
        }
        [stack removeLastObject];
        [stack addObject:@(result)];
    }
    return [stack.lastObject doubleValue];
}

@end
