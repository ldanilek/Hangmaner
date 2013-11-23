//
//  HMDrawerView.h
//  Hangmaner
//
//  Created by Lee Danilek on 9/25/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface HMDrawerView : UIView

- (void)addPart;
- (void)removePart;
- (void)removeAllParts;
- (int)partCount;
- (void)setPartCount:(int)partCount;

@end
