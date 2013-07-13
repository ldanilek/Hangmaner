//
//  HMSettings.m
//  Hangmaner
//
//  Created by Lee Danilek on 7/13/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "HMSettings.h"

@implementation HMSettings

#define KEYBOARD_KEY @"keyboard layout"

+ (HMKeyboardLayout)keyboardLayout {
    return [[NSUserDefaults standardUserDefaults] integerForKey:KEYBOARD_KEY];
}

+ (BOOL)setKeyboardLayout:(HMKeyboardLayout)layout {
    [[NSUserDefaults standardUserDefaults] setInteger:layout forKey:KEYBOARD_KEY];
    return [[NSUserDefaults standardUserDefaults] synchronize];
}

@end
