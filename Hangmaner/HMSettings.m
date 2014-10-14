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
#define DISPLAY_STATS_KEY @"display statistics"

+ (HMKeyboardLayout)keyboardLayout {
    return (HMKeyboardLayout)[[NSUserDefaults standardUserDefaults] integerForKey:KEYBOARD_KEY];
}

+ (BOOL)setKeyboardLayout:(HMKeyboardLayout)layout {
    [[NSUserDefaults standardUserDefaults] setInteger:layout forKey:KEYBOARD_KEY];
    return [[NSUserDefaults standardUserDefaults] synchronize];
}

+ (BOOL)setDisplayStats:(BOOL)displayStats {
    [[NSUserDefaults standardUserDefaults] setObject:[NSNumber numberWithBool:displayStats] forKey:DISPLAY_STATS_KEY];
    return [[NSUserDefaults standardUserDefaults] synchronize];
}

+ (BOOL)displayStats {
    if (![[NSUserDefaults standardUserDefaults] objectForKey:DISPLAY_STATS_KEY]) {
        [self setDisplayStats:YES];
        return YES;
    }
    return [[NSUserDefaults standardUserDefaults] boolForKey:DISPLAY_STATS_KEY];
}

@end
