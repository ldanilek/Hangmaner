//
//  NSArray+Convenience.m
//  Hangmaner
//
//  Created by Lee Danilek on 7/1/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "NSArray+Convenience.h"

@implementation NSArray (Convenience)

- (NSArray *)flattened {
    NSMutableArray *flattened = [NSMutableArray array];
    for (id obj in self) {
        if ([obj respondsToSelector:@selector(flattened)]) {
            [flattened addObjectsFromArray:[obj flattened]];
        } else {
            [flattened addObject:obj];
        }
    }
    return [flattened copy];
}

- (NSUInteger)countOfObjectsPassing:(BOOL (^)(id))filter {
    NSUInteger count = 0;
    for (id obj in self) {
        if (filter(obj)) {
            count++;
        }
    }
    return count;
}

@end
