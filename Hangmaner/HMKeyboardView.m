//
//  HMKeyboardView.m
//  Hangmaner
//
//  Created by Lee Danilek on 7/12/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "HMKeyboardView.h"

@implementation HMKeyboardView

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
    return CGRectMake(column*keyWidth, row*keyHeight, keyWidth, keyHeight);
}

- (NSString *)letterForPoint:(CGPoint)point {
    int row = point.y/[self keyHeight];
    int column = point.x/[self keyWidth];
    return [self.dataSource lettersForRow:row][column];
}

- (void)setDataSource:(id<HMKeyboardDataSource>)dataSource {
    _dataSource=dataSource;
    
    int rowCount = [self.dataSource rowCount];
    
    for (int row=0; row<rowCount; row++) {
        NSArray *letters = [self.dataSource lettersForRow:row];
        for (int column=0; column<letters.count; column++) {
            NSString *letter = letters[column];
            //UIButton *button = [UIButton buttonWithType:UIButtonTypeRoundedRect];
            UILabel *label = [[UILabel alloc] initWithFrame:[self rectForColumn:column row:row]];
            label.text=letter;
            label.textAlignment=NSTextAlignmentCenter;
            [self addSubview:label];
        }
    }
}

- (id)initWithCoder:(NSCoder *)aDecoder {
    if (self=[super initWithCoder:aDecoder]) {
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tap:)];
        [self addGestureRecognizer:tap];
    }
    return self;
}

- (void)tap:(UITapGestureRecognizer *)tap {
    CGPoint point = [tap locationInView:tap.view];
    NSString *letter = [self letterForPoint:point];
    [self.delegate keyPressed:letter];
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
