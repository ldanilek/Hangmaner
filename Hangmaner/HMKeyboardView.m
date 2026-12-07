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
    if (_layout!=HMKeyboardQwerty && _layout!=HMKeyboardDvorak && _layout!=HMKeyboardColemak && _layout!=HMKeyboardAlphabet) {
        _layout=[HMSettings keyboardLayout];
    }
    return _layout;
}

- (int)offsetForRow:(int)row {
    int columnsInRow = (int)[self.dataSource lettersForRow:row].count;
    int totalKeyWidth = [self keyWidth]*columnsInRow;
    return (self.frame.size.width-totalKeyWidth)/2;
}

- (int)keyWidth {
    return self.frame.size.width/[self.dataSource maxColumnCount];
}

- (int)keyHeight {
    int rowCount = [self.dataSource rowCount];
    return self.frame.size.height/rowCount;
}

- (CGRect)rectForColumn:(int)column row:(int)row {
    int keyWidth = [self keyWidth];
    int keyHeight = [self keyHeight];
    return CGRectMake(column*keyWidth+[self offsetForRow:row], row*keyHeight, keyWidth, keyHeight);
}

- (NSString *)letterForPoint:(CGPoint)point {
    int row = point.y/[self keyHeight];
    int column = (point.x-[self offsetForRow:row])/[self keyWidth];
    NSArray *letters = [self.dataSource lettersForRow:row];
    if (column<letters.count) {
        return letters[column];
    }
    return nil;
}

- (NSArray *)keys {
    if (!_keys) {
        NSMutableArray *keys = [NSMutableArray arrayWithCapacity:[self.dataSource rowCount]];
        int rowCount = [self.dataSource rowCount];
        for (int row=0; row<rowCount; row++) {
            NSArray *letters = [self.dataSource lettersForRow:row];
            NSMutableArray *rowArray = [NSMutableArray arrayWithCapacity:letters.count];
            for (int column=0; column<letters.count; column++) {
                NSString *letter = letters[column];
                UILabel *label = [[UILabel alloc] initWithFrame:[self rectForColumn:column row:row]];
                label.text=letter;
                label.textAlignment=NSTextAlignmentCenter;
                [self addSubview:label];
                [rowArray addObject:label];
            }
            [keys addObject:[rowArray copy]];
        }
        _keys=[keys copy];
        [self reloadData];
    }
    return _keys;
}

- (void)reloadData {
    if (self.layout!=[HMSettings keyboardLayout]) {
        [self.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
        self.keys=nil;
        self.layout=[HMSettings keyboardLayout];
    }
    for (int row=0; row<[self.dataSource rowCount]; row++) {
        NSArray *letters = [self.dataSource lettersForRow:row];
        NSArray *labels = self.keys[row];
        
        for (int column=0; column<letters.count; column++) {
            NSString *letter = letters[column];
            UILabel *label = labels[column];
            label.backgroundColor=[UIColor clearColor];
            
            int fontSize = UIUserInterfaceIdiomPad==[[UIDevice currentDevice] userInterfaceIdiom]?30:18;
            
            if ([self.dataSource letterWasGuessedRight:letter]) {
                label.transform=CGAffineTransformIdentity;
                label.font=[UIFont systemFontOfSize:fontSize];
                label.alpha=1;
                label.textColor=[UIColor greenColor];
            } else if ([self.dataSource letterWasGuessedWrong:letter]) {
                label.transform=CGAffineTransformIdentity;
                label.font=[UIFont systemFontOfSize:fontSize];
                label.alpha=1;
                label.textColor=[UIColor redColor];
                label.font=[UIFont systemFontOfSize:fontSize*.8];
            } else {
                if (self.displaysStats&&[self.dataSource hasLoaded]) {
                    label.textColor=[UIColor blackColor];
                    label.font=[UIFont systemFontOfSize:fontSize];
                    label.alpha=1;
                    if ([self.dataSource letterIsBest:letter]) {
                        label.textColor=[UIColor blueColor];
                        label.font=[UIFont boldSystemFontOfSize:fontSize*1.2];
                    }
                    double percentage = [self.dataSource percentageForLetter:letter]/100.0;
                    label.alpha = .2+.8*(percentage);
                    double scale =0.8+percentage;
                    label.transform=CGAffineTransformMakeScale(scale, scale);
                } else if (!self.displaysStats) {
                    label.alpha=1;
                    label.textColor=[UIColor blackColor];
                    label.font=[UIFont systemFontOfSize:fontSize];
                    label.transform=CGAffineTransformIdentity;
                }
                label.alpha*=[self.dataSource enableLetter:letter];
            }
        }
    }
}

- (void)setDataSource:(id<HMKeyboardDataSource>)dataSource {
    _dataSource=dataSource;
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[super initWithCoder:aDecoder]) {
        self.layout=100;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tap:)];
        [self addGestureRecognizer:tap];
    }
    return self;
}

- (void)tap:(UITapGestureRecognizer *)tap {
    CGPoint point = [tap locationInView:tap.view];
    NSString *letter = [self letterForPoint:point];
    if ([self.dataSource enableLetter:letter]) [self.delegate keyPressed:letter];
}

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    // Drawing code
}
*/

@end
