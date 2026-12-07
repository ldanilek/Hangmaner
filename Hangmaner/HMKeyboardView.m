//
//  HMKeyboardView.m
//  Hangmaner
//
//  Created by Lee Danilek on 7/12/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "HMKeyboardView.h"

@interface HMKeyboardView ()

@property (strong, nonatomic) NSArray *keys;//array of rows of keys

@end

@implementation HMKeyboardView

- (HMKeyboardLayout)layout {
    if (_layout != HMKeyboardQwerty && _layout != HMKeyboardDvorak && _layout != HMKeyboardColemak && _layout != HMKeyboardAlphabet) {
        _layout = [HMSettings keyboardLayout];
    }
    return _layout;
}

- (CGFloat)offsetForRow:(int)row {
    NSInteger columnsInRow = [self.dataSource lettersForRow:row].count;
    CGFloat totalKeyWidth = [self keyWidth] * columnsInRow;
    return (self.bounds.size.width - totalKeyWidth) / 2.0;
}

- (CGFloat)keyWidth {
    int maxCols = [self.dataSource maxColumnCount];
    if (maxCols <= 0) {
        return 0;
    }
    return self.bounds.size.width / (CGFloat)maxCols;
}

- (CGFloat)keyHeight {
    int rowCount = [self.dataSource rowCount];
    if (rowCount <= 0) {
        return 0;
    }
    return self.bounds.size.height / (CGFloat)rowCount;
}

- (CGRect)rectForColumn:(int)column row:(int)row {
    CGFloat keyWidth = [self keyWidth];
    CGFloat keyHeight = [self keyHeight];
    return CGRectMake(column * keyWidth + [self offsetForRow:row], row * keyHeight, keyWidth, keyHeight);
}

- (NSString *)letterForPoint:(CGPoint)point {
    CGFloat keyHeight = [self keyHeight];
    CGFloat keyWidth = [self keyWidth];
    if (keyHeight <= 0 || keyWidth <= 0) {
        return nil;
    }
    int rowCount = [self.dataSource rowCount];
    int row = (int)floor(point.y / keyHeight);
    if (row < 0 || row >= rowCount) {
        return nil;
    }
    NSArray *letters = [self.dataSource lettersForRow:row];
    int column = (int)floor((point.x - [self offsetForRow:row]) / keyWidth);
    if (column >= 0 && column < (int)letters.count) {
        return letters[column];
    }
    return nil;
}

- (NSArray *)keys {
    if (!_keys && self.dataSource) {
        int rowCount = [self.dataSource rowCount];
        NSMutableArray *keys = [NSMutableArray arrayWithCapacity:rowCount];
        for (int row = 0; row < rowCount; row++) {
            NSArray *letters = [self.dataSource lettersForRow:row];
            NSMutableArray *rowArray = [NSMutableArray arrayWithCapacity:letters.count];
            for (int column = 0; column < (int)letters.count; column++) {
                NSString *letter = letters[column];
                UILabel *label = [[UILabel alloc] initWithFrame:[self rectForColumn:column row:row]];
                label.text = letter;
                label.textAlignment = NSTextAlignmentCenter;
                label.isAccessibilityElement = YES;
                label.accessibilityLabel = letter;
                label.accessibilityIdentifier = [NSString stringWithFormat:@"key_%@", letter];
                [self addSubview:label];
                [rowArray addObject:label];
            }
            [keys addObject:[rowArray copy]];
        }
        _keys = [keys copy];
    }
    return _keys;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    if (!_keys || !self.dataSource) {
        return;
    }
    int rowCount = [self.dataSource rowCount];
    for (int row = 0; row < rowCount && row < (int)_keys.count; row++) {
        NSArray *labels = _keys[row];
        for (int column = 0; column < (int)labels.count; column++) {
            UILabel *label = labels[column];
            CGRect targetRect = [self rectForColumn:column row:row];
            label.bounds = CGRectMake(0, 0, targetRect.size.width, targetRect.size.height);
            label.center = CGPointMake(CGRectGetMidX(targetRect), CGRectGetMidY(targetRect));
        }
    }
}

- (void)reloadData {
    if (!self.dataSource) {
        return;
    }
    if (self.layout != [HMSettings keyboardLayout]) {
        [self.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
        self.keys = nil;
        self.layout = [HMSettings keyboardLayout];
    }
    NSArray *allKeys = self.keys;
    CGFloat fontSize = ([UIDevice currentDevice].userInterfaceIdiom == UIUserInterfaceIdiomPad) ? 30.0 : 18.0;
    for (int row = 0; row < [self.dataSource rowCount] && row < (int)allKeys.count; row++) {
        NSArray *letters = [self.dataSource lettersForRow:row];
        NSArray *labels = allKeys[row];

        for (int column = 0; column < (int)letters.count && column < (int)labels.count; column++) {
            NSString *letter = letters[column];
            UILabel *label = labels[column];
            label.backgroundColor = [UIColor clearColor];

            if ([self.dataSource letterWasGuessedRight:letter]) {
                label.transform = CGAffineTransformIdentity;
                label.font = [UIFont systemFontOfSize:fontSize];
                label.alpha = 1.0;
                label.textColor = [UIColor systemGreenColor];
            } else if ([self.dataSource letterWasGuessedWrong:letter]) {
                label.transform = CGAffineTransformIdentity;
                label.alpha = 1.0;
                label.textColor = [UIColor systemRedColor];
                label.font = [UIFont systemFontOfSize:fontSize * 0.8];
            } else {
                if (self.displaysStats && [self.dataSource hasLoaded]) {
                    label.textColor = [UIColor labelColor];
                    label.font = [UIFont systemFontOfSize:fontSize];
                    label.alpha = 1.0;
                    if ([self.dataSource letterIsBest:letter]) {
                        label.textColor = [UIColor systemBlueColor];
                        label.font = [UIFont boldSystemFontOfSize:fontSize * 1.2];
                    }
                    double percentage = [self.dataSource percentageForLetter:letter] / 100.0;
                    label.alpha = 0.2 + 0.8 * percentage;
                    double scale = 0.8 + percentage;
                    label.transform = CGAffineTransformMakeScale(scale, scale);
                } else if (!self.displaysStats) {
                    label.alpha = 1.0;
                    label.textColor = [UIColor labelColor];
                    label.font = [UIFont systemFontOfSize:fontSize];
                    label.transform = CGAffineTransformIdentity;
                }
                label.alpha *= [self.dataSource enableLetter:letter] ? 1.0 : 0.0;
            }
        }
    }
    [self setNeedsLayout];
}

- (void)setDataSource:(id<HMKeyboardDataSource>)dataSource {
    _dataSource = dataSource;
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self = [super initWithCoder:aDecoder]) {
        self.layout = (HMKeyboardLayout)-1;
        self.backgroundColor = [UIColor secondarySystemBackgroundColor];
        self.accessibilityIdentifier = @"hangmanKeyboard";
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tap:)];
        [self addGestureRecognizer:tap];
    }
    return self;
}

- (void)tap:(UITapGestureRecognizer *)tap {
    CGPoint point = [tap locationInView:tap.view];
    NSString *letter = [self letterForPoint:point];
    if (letter && [self.dataSource enableLetter:letter]) {
        [self.delegate keyPressed:letter];
    }
}

@end
