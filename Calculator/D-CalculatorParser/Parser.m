//
//  Parser.m
//  Calculator
//
//  Created by 秋雨梧桐叶落莳 on 2026/7/24.
//

#import "Parser.h"

@implementation Parser

- (NSString *)outPutWithInput:(NSArray *)outPut {
    return [NSString stringWithFormat:@"%g", [self meddleToBehind:outPut]];
}

- (double)meddleToBehind:(NSArray *)input {
    NSLog(@"%@", input);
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
    if ([str isEqualToString:@"+"] || [str isEqualToString:@"-"] || [str isEqualToString:@"×"] || [str isEqualToString:@"÷"] || [str isEqualToString:@"("] || [str isEqualToString:@")"]) {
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
        } else {
            result = [stack.lastObject doubleValue] / result;
        }
        [stack removeLastObject];
        [stack addObject:@(result)];
    }
    return [stack.lastObject doubleValue];
}

@end
