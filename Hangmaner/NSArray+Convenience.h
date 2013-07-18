//
//  NSArray+Convenience.h
//  Hangmaner
//
//  Created by Lee Danilek on 7/1/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

@interface NSArray (Convenience)

- (NSArray *)flattened;
- (NSUInteger)countOfObjectsPassing:(BOOL(^)(id object))filter;

@end
