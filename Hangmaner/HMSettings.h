//
//  HMSettings.h
//  Hangmaner
//
//  Created by Lee Danilek on 7/13/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef enum {
    HMKeyboardQwerty,
    HMKeyboardAlphabet,
    HMKeyboardDvorak,
    HMKeyboardColemak,
} HMKeyboardLayout;

@interface HMSettings : NSObject

+ (HMKeyboardLayout)keyboardLayout;
+ (BOOL)setKeyboardLayout:(HMKeyboardLayout)layout;

+ (BOOL)displayStats;
+ (BOOL)setDisplayStats:(BOOL)displayStats;

@end
