//
//  HMObject.h
//  Hangmaner
//
//  Created by Lee Danilek on 6/15/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

#define PLACEHOLDERS @[@" ", @"_", @"-"]
#define DEFAULT_PLACEHOLDER @"-"

@interface HMObject : NSObject

@property (nonatomic, readonly) NSArray *bestLetters;
@property (nonatomic, readonly) NSArray *words;

@property (nonatomic, strong) NSSet *guessedLetters;
@property (nonatomic, strong) NSString *hangman;

- (int)percentForLetter:(NSString *)letter;

+ (id)blankHangmanWithLetters:(int)letterCount;
+ (id)hangmanWithConfiguration:(NSString *)config;
+ (id)hangmanWithConfiguration:(NSString *)config guessedLetters:(NSSet *)guessedLetters;

- (void)loadWithCompletion:(void(^)(void))completion;

- (BOOL)hasLoaded;

@end
