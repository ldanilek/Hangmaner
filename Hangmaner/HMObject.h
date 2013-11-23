//
//  HMObject.h
//  Hangmaner
//
//  Created by Lee Danilek on 6/15/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import <Foundation/Foundation.h>

#define WORD_SEPARATOR @" "
#define PLACEHOLDER @"-"

@interface HMObject : NSObject <NSCopying>

+ (NSString *)randomSpecialPhrase;

+ (NSArray *)allWords;
- (NSArray *)words;

//used for accessing and displaying stats
@property (nonatomic, readonly) NSArray *bestLetters;
@property (nonatomic, readonly) NSArray *possibles;//array of arrays
- (NSString *)bestLetter;

//only essential part for reconstruction
@property (nonatomic, strong) NSSet *guessedLetters; //any strings >1 letter is an impossible word
@property (nonatomic, strong) NSString *hangman;
@property (nonatomic, strong) NSString *knownSolution;//for automatic guessing, absolutely can be nil

- (void)guessLetter:(NSString *)letter;

- (NSSet *)lettersGuessedWrong;
- (NSSet *)lettersGuessedRight;

- (double)allPhraseCount;

- (int)percentForLetter:(NSString *)letter;

- (BOOL)sameWordLengthsAsHangman:(HMObject *)hangman;

//+ (int(^)(void))randomize;
+ (NSString *)randomWord;
+ (id)randomWithWordCount:(int)wordCount;

+ (id)blankHangmanWithLetters:(int)letterCount;
+ (id)blankHangmanWithWordLetters:(NSString *)letters;//input "4 3" to get "---- ---"
+ (id)blankHangmanWithWords:(NSString *)words;//input "hello there" to get "----- -----"
+ (id)hangmanWithConfiguration:(NSString *)config;
+ (id)hangmanWithConfiguration:(NSString *)config guessedLetters:(NSSet *)guessedLetters;
+ (id)hangmanWithConfiguration:(NSString *)config guessedLetters:(NSSet *)guessedLetters knownSolution:(NSString *)solution;

//calculates possibles and best letters
//not necessary unless displaying statistics
- (void)loadWithCompletion:(void(^)(void))completion;

- (BOOL)hasLoaded;
- (BOOL)solved;

- (void)clearOutMemory;

+ (NSUInteger)wrongGuessesWhenLogicallySolvingForPhrase:(NSString *)phrase;
+ (NSUInteger)parForPhrase:(NSString *)phrase;

- (NSArray *)possibleLetters;

@end
