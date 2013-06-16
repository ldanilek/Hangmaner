//
//  HMObject.m
//  Hangmaner
//
//  Created by Lee Danilek on 6/15/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "HMObject.h"

@interface HMObject ()

@property (strong, nonatomic) NSArray *possibleLetters;

@end



@implementation HMObject

- (BOOL)hasLoaded {
    return !!_words;
}

#define LEXICON @"enable1.txt"
#define WORD_SEPARATOR @"\r\n"

- (void)loadWithCompletion:(void (^)(void))completion {
    [[[NSOperationQueue alloc] init] addOperation:[NSBlockOperation blockOperationWithBlock:^{
        [self words];
        [self bestLetters];
        [[NSOperationQueue mainQueue] addOperation:[NSBlockOperation blockOperationWithBlock:completion]];
    }]];
}

+ (id)blankHangmanWithLetters:(int)letterCount {
    NSMutableString *config = [NSMutableString stringWithCapacity:letterCount];
    while (config.length<letterCount) {
        [config appendString:DEFAULT_PLACEHOLDER];
    }
    return [self hangmanWithConfiguration:[config copy]];
}

+ (id)hangmanWithConfiguration:(NSString *)config {
    NSMutableSet *guesses = [NSMutableSet setWithCapacity:config.length];
    for (int i = 0; i<config.length; i++) {
        NSString *letter = [config substringWithRange:NSMakeRange(i, 1)];
        if (![PLACEHOLDERS containsObject:letter]) {
            [guesses addObject:letter];
        }
    }
    return [self hangmanWithConfiguration:config guessedLetters:[guesses copy]];
}

+ (id)hangmanWithConfiguration:(NSString *)config guessedLetters:(NSSet *)guessedLetters {
    HMObject *hangman = [[self alloc] init];
    hangman.hangman=config;
    hangman.guessedLetters=guessedLetters;
    return hangman;
}

+ (NSArray *)allWords {
    static NSArray *allWords;
    if (!allWords) {
        NSError *error;
        NSString *wordstxt = [NSString stringWithContentsOfFile:[[[NSBundle mainBundle] bundlePath] stringByAppendingPathComponent:LEXICON] encoding:NSStringEncodingConversionAllowLossy error:&error];
        if (error) {
            NSLog(@"error: %@", error);
        }
        allWords = [wordstxt componentsSeparatedByString:WORD_SEPARATOR];
    }
    return allWords;
}

static BOOL hangmanCouldBeWord(NSString *hangman, NSString *word, NSSet *alreadyGuessed) {
    if (hangman.length!=word.length) {
        return NO;
    }
    for (int i=0; i<hangman.length; i++) {
        NSString *hangmanLetter = [hangman substringWithRange:NSMakeRange(i, 1)];
        NSString *wordLetter = [word substringWithRange:NSMakeRange(i, 1)];
        if (![PLACEHOLDERS containsObject:hangmanLetter]) {
            if (![hangmanLetter isEqual:wordLetter]) {
                return NO;
            }
        } else if ([alreadyGuessed containsObject:wordLetter]) {
            return NO;
        }
    }
    return YES;
}

@synthesize words=_words;
@synthesize bestLetters=_bestLetters;

- (NSArray *)words {
    if (!_words) {
        NSMutableArray *words = [NSMutableArray array];
        for (NSString *word in [self.class allWords]) {
            if (hangmanCouldBeWord(self.hangman, [word lowercaseString], self.guessedLetters)) {
                [words addObject:word];
            }
        }
        _words = [words copy];
    }
    return _words;
}

- (NSArray *)possibleLetters {
    if (!_possibleLetters) {
        NSMutableArray *letters = [NSMutableArray arrayWithObjects:@"a", @"b",@"c",@"d",@"e",@"f",@"g",@"h",@"i",@"j",@"k",@"l",@"m",@"n",@"o",@"p",@"q",@"r",@"s",@"t",@"u",@"v",@"w",@"x",@"y",@"z", nil];
        for (int i = 25; i>=0; i--) {
            if ([self.guessedLetters containsObject:letters[i]]) {
                [letters removeObjectAtIndex:i];
            }
        }
        _possibleLetters = [letters copy];
    }
    return _possibleLetters;
}

- (NSArray *)wordsContainingLetter:(NSString *)letter {
    NSMutableArray *words = [NSMutableArray array];
    for (NSString *word in [self words]) {
        if ([[word lowercaseString] rangeOfString:letter].length==1) {
            [words addObject:word];
        }
    }
    return [words copy];
}

- (NSArray *)bestLetters {
    if (!_bestLetters) {
        _bestLetters = [[[self possibleLetters] sortedArrayUsingComparator:^NSComparisonResult(id obj1, id obj2) {
            int obj1count = [self wordsContainingLetter:obj1].count;
            int obj2count = [self wordsContainingLetter:obj2].count;
            if (obj1count>obj2count) {
                return NSOrderedAscending;
            } else if (obj2count>obj1count) {
                return NSOrderedDescending;
            } else {
                return NSOrderedSame;
            }
        }] filteredArrayUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(id evaluatedObject, NSDictionary *bindings) {
            return [self wordsContainingLetter:evaluatedObject].count!=0;
        }]];
    }
    return _bestLetters;
}

- (int)percentForLetter:(NSString *)letter {
    int wordCount = [self wordsContainingLetter:letter].count;
    return self.words.count?100*wordCount/self.words.count:0;
}

- (void)setHangman:(NSString *)hangman {
    _hangman=[hangman stringByReplacingOccurrencesOfString:@" " withString:DEFAULT_PLACEHOLDER];
    _words=nil;
    _bestLetters=nil;
    self.possibleLetters=nil;
}

@synthesize guessedLetters=_guessedLetters;

- (NSSet *)guessedLetters {
    if (!_guessedLetters) {
        _guessedLetters=[NSSet set];
    }
    return _guessedLetters;
}

- (void)setGuessedLetters:(NSSet *)guessedLetters {
    _guessedLetters=guessedLetters;
    _words=nil;
    _bestLetters=nil;
    self.possibleLetters=nil;
}

@end
