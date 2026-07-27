//
//  CalculatorEngine.m
//  Calculator
//
//  Created by 秋雨梧桐叶落莳 on 2026/7/24.
//

#import "CalculatorEngine.h"

typedef enum : NSUInteger {
    NumberInput,
    OperatorInput,
    EqualInput,
    PointInput,
    LeftInput,
    RightInput,
    ACInput,
    NegativeInput,
    nilInput
} CalculatorMode;

@interface CalculatorEngine ()
@property (nonatomic, assign) BOOL canPoint;
@property (nonatomic, assign) NSInteger leftCount;

@property (nonatomic, strong) NSMutableString *currentNumber;
@property (nonatomic, strong) NSMutableArray *token;
@property (nonatomic, assign) CalculatorMode mode;

@property (nonatomic, strong) Parser *parser;
@end

@implementation CalculatorEngine

- (instancetype)init
{
    self = [super init];
    if (self) {
        self.token = [NSMutableArray array];
        self.currentNumber = [NSMutableString string];
        self.canPoint = YES;
        self.leftCount = 0;
        [self input:@"AC"];
        self.parser = [[Parser alloc] init];
    }
    return self;
}

- (NSString *)input:(NSString *)input {
    if ([self isNumber:input]) {
        return [self inputNumber:input];
    }
    if ([self isOperator:input]) {
        return [self inputOperator:input];
    }
    if ([self isEqualInput:input]) {
        return [self inputEqual];
    }
    if ([self isAC:input]) {
        if (self.clear) {
            self.clear();
        }
        return [self inputAC];
    }
    if ([self isPoint:input]) {
        return [self inputPoint:input];
    }
    if ([self isLeft:input]) {
        return [self inputLeft:input];
    }
    if ([self isRight:input]) {
        return [self inputRight:input];
    }
    if ([self isDelete:input]) {
        return [self inputDelete];
    }
    if ([input isEqualToString:@"inf"]) {
        self.mode = LeftInput;
        self.currentNumber = [NSMutableString string];
        self.canPoint = YES;
        self.leftCount = 0;
        return @"inf";
    }
    return @"0";
}

- (NSString *)inputNumber:(NSString *)input {
    if (self.mode == ACInput || self.mode == EqualInput) {
        self.canPoint = YES;
        self.currentNumber = [NSMutableString string];
        [self.currentNumber appendString:input];
        self.mode = NumberInput;
        return [self appendStrings];
    } else if (self.mode == RightInput) {
        self.currentNumber = [NSMutableString string];
        [self.token addObject:@"×"];
        [self.currentNumber appendString:input];
        self.mode = NumberInput;
        return [self appendStrings];
    }
    [self.currentNumber appendString:input];
    self.mode = NumberInput;
    return [self appendStrings];
}

- (NSString *)inputOperator:(NSString *)input {
    if (self.mode == PointInput || self.mode == NegativeInput) {
        return [self appendStrings];
    }
    if ([input isEqualToString:@"-"]) {
        if (self.mode == RightInput || self.mode == EqualInput || self.mode == NumberInput) {
            self.canPoint = YES;
            self.mode = OperatorInput;
            if (self.currentNumber.length > 0) {
                [self.token addObject:self.currentNumber];
            }
            self.currentNumber = [NSMutableString string];
            [self.token addObject:input];
            return [self appendStrings];
        } else if (self.mode == LeftInput) {
            self.currentNumber = [NSMutableString string];
            [self.currentNumber appendString:input];
            self.mode = NegativeInput;
            return [self appendStrings];
        } else if (self.mode == ACInput) {
            self.currentNumber = [NSMutableString string];
            [self.token addObject:input];
            self.mode = NegativeInput;
            return [self appendStrings];
        } else {
            [self.currentNumber appendString:input];
            self.mode = NegativeInput;
            return [self appendStrings];
        }
    } else {
        if (self.mode == NumberInput || self.mode == EqualInput) {
            self.canPoint = YES;
            if (self.currentNumber.length > 0) {
                [self.token addObject:self.currentNumber];
            }
            self.currentNumber = [NSMutableString string];
            [self.token addObject:input];
            self.mode = OperatorInput;
            return [self appendStrings];
        } else if (self.mode == RightInput) {
            [self.token addObject:input];
            self.mode = OperatorInput;
            return [self appendStrings];
        } else if (self.mode == ACInput) {
            [self.token addObject:self.currentNumber];
            self.currentNumber = [NSMutableString string];
            [self.token addObject:input];
            self.mode = OperatorInput;
            return [self appendStrings];
        } else if (self.mode == OperatorInput) {
            [self.token removeLastObject];
            [self.token addObject:input];
            return [self appendStrings];
        }
        return [self appendStrings];
    }
}

- (NSString *)inputEqual {
    if (self.mode == NumberInput || self.mode == RightInput || self.mode == PointInput) {
        if (self.mode == PointInput) {
            [self.currentNumber deleteCharactersInRange:NSMakeRange(self.currentNumber.length - 1, 1)];
        }
        self.canPoint = NO;
        if (self.currentNumber.length > 0) {
            [self.token addObject:self.currentNumber];
        }
        self.currentNumber = [NSMutableString string];
        self.mode = EqualInput;
        for (NSInteger i = self.leftCount; i > 0; i--) {
            [self.token addObject:@")"];
        }
        self.leftCount = 0;
        if (self.upLoad) {
            self.upLoad([self appendStrings]);
        }
        NSString *result = [self.parser outPutWithInput:self.token];
        
        [self.token removeAllObjects];
        [self.currentNumber appendString:result];
        NSString *ret = [self appendStrings];
        if ([result isEqualToString:@"未定义"] || [result isEqualToString:@"错误"] || [result isEqualToString:@"0"]) {
            self.currentNumber = [NSMutableString string];
            [self.currentNumber appendString:@"0"];
        }
        return ret;
    }
    return [self appendStrings];
}

- (NSString *)inputAC {
    self.mode = ACInput;
    [self.token removeAllObjects];
    self.currentNumber = [NSMutableString string];
    [self.currentNumber appendString:@"0"];
    self.canPoint = YES;
    self.leftCount = 0;
    return [self appendStrings];
}

- (NSString *)inputPoint:(NSString *)input {
    if (self.canPoint == NO || (self.mode != NumberInput && self.mode != ACInput)) {
        return [self appendStrings];
    }
    self.canPoint = NO;
    self.mode = PointInput;
    [self.currentNumber appendString:input];
    return [self appendStrings];
}

- (NSString *)inputLeft:(NSString *)input {
    if (self.mode == PointInput) {
        return [self appendStrings];
    }
    self.leftCount++;
    if (self.mode == NegativeInput) {
        [self.token addObject:self.currentNumber];
        self.currentNumber = [NSMutableString string];
        [self.token addObject:input];
        self.mode = LeftInput;
        return [self appendStrings];
    }
    if (self.mode == EqualInput || self.mode == NumberInput || self.mode == RightInput) {
        self.canPoint = YES;
        if (self.currentNumber.length > 0) {
            [self.token addObject:self.currentNumber];
        }
        [self.token addObject:@"×"];
        [self.token addObject:input];
        self.currentNumber = [NSMutableString string];
        self.mode = LeftInput;
        return [self appendStrings];
    } else if (self.mode == ACInput) {
        [self.token addObject:input];
        self.currentNumber = [NSMutableString string];
        self.mode = LeftInput;
        return [self appendStrings];
    } else {
        [self.token addObject:input];
        self.mode = LeftInput;
        return [self appendStrings];
    }
}

- (NSString *)inputRight:(NSString *)input {
    if (self.leftCount <= 0) {
        return [self appendStrings];
    }
    if (self.mode == NumberInput) {
        self.canPoint = YES;
        self.leftCount--;
        [self.token addObject:self.currentNumber];
        self.currentNumber = [NSMutableString string];
        [self.token addObject:input];
        self.mode = RightInput;
        return [self appendStrings];
    } else if (self.mode == RightInput) {
        self.leftCount--;
        [self.token addObject:input];
        self.mode = RightInput;
        return [self appendStrings];
    } else {
        return [self appendStrings];
    }
}

- (NSString *)inputDelete {
    if (self.currentNumber.length > 0) {
        if (self.currentNumber.length == 1 && self.token.count == 0) {
            [self input:@"AC"];
            return [self appendStrings];
        }
        NSInteger index = self.currentNumber.length - 1;
        BOOL isPoint = NO;
        if ([self isPoint:[self.currentNumber substringWithRange:NSMakeRange(index, 1)]]) {
            isPoint = YES;
        }
        [self.currentNumber deleteCharactersInRange:NSMakeRange(index, 1)];//
        if (isPoint) {
            self.canPoint = YES;
            self.mode = NumberInput;
            return [self appendStrings];
        }
        if (self.currentNumber.length == 0) {
            NSString *last = self.token.lastObject;
            if (last.length == 1) {
                if ([self isOperator:last]) {
                    self.mode = OperatorInput;
                } else if ([self isLeft:last]) {
                    self.mode = LeftInput;
                } else {
                    self.mode = RightInput;
                }
                return [self appendStrings];
            } else {//数字
                self.currentNumber = [last mutableCopy];
                [self.token removeLastObject];
                self.mode = NumberInput;
                return [self appendStrings];
            }
        } else if (self.currentNumber.length == 1) {
            if ([self isOperator:self.currentNumber]) {
                self.mode = NegativeInput;
            } else {
                self.mode = NumberInput;
            }
            return [self appendStrings];
        } else {
            NSString *str = [self.currentNumber substringWithRange:NSMakeRange(self.currentNumber.length - 1, 1)];
            if ([self isPoint:str]) {
                self.canPoint = NO;
                self.mode = PointInput;
            } else {
                self.mode = NumberInput;
            }
            return [self appendStrings];
        }
    } else {
        NSString *isRight = [self.token lastObject];
        if ([self isRight:isRight]) {
            self.leftCount++;
        } else if ([self isLeft:isRight]) {
            self.leftCount--;
        }
        [self.token removeLastObject];
        NSString *last = self.token.lastObject;
        if ([self isOperator:last]) {
            self.mode = OperatorInput;
        } else if ([self isLeft:last]) {
            self.mode = LeftInput;
        } else if ([self isRight:last]) {
            self.mode = RightInput;
        } else {
            self.mode = NumberInput;
            self.currentNumber = [self.token.lastObject mutableCopy];
            [self.token removeLastObject];
        }
        return [self appendStrings];
    }
}

- (BOOL)isNumber:(NSString *)input {
    char ch = [input characterAtIndex:0];
    if (ch >= '0' && ch <= '9') {
        return YES;
    }
    return NO;
}

- (BOOL)isOperator:(NSString *)input {
    if ([input isEqualToString:@"+"] || [input isEqualToString:@"-"] || [input isEqualToString:@"×"] || [input isEqualToString:@"÷"]) {
        return YES;
    }
    return NO;
}

- (BOOL)isEqualInput:(NSString *)input {
    if ([input isEqualToString:@"="]) {
        return YES;
    }
    return NO;
}

- (BOOL)isAC:(NSString *)input {
    if ([input isEqualToString:@"AC"]) {
        return YES;
    }
    return NO;
}

- (BOOL)isPoint:(NSString *)input {
    if ([input isEqualToString:@"."]) {
        return YES;
    }
    return NO;
}

- (BOOL)isLeft:(NSString *)input {
    if ([input isEqualToString:@"("]) {
        return YES;
    }
    return NO;
}

- (BOOL)isRight:(NSString *)input {
    if ([input isEqualToString:@")"]) {
        return YES;
    }
    return NO;
}

- (BOOL)isDelete:(NSString *)input {
    if ([input isEqualToString:@"delete.left"]) {
        return YES;
    }
    return NO;
}

- (NSString *)appendStrings {
    for (NSInteger i = 0; i < self.token.count; i++) {
        NSMutableString *str = self.token[i];
        if ([self isNumber:str]) {
            self.token[i] = [NSString stringWithFormat:@"%g", [str doubleValue]];
        }
    }
    NSMutableString *str = [NSMutableString string];
    for (NSString *nums in self.token) {
        [str appendString:nums];
    }
    [str appendString:self.currentNumber];
    return str;
}

@end
