//
//  HMObject.m
//  Hangmaner
//
//  Created by Lee Danilek on 6/15/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "HMObject.h"
#import "NSArray+Convenience.h"

@interface HMObject ()

@property (strong, nonatomic) NSArray *possibleLetters;
@property (strong, nonatomic) NSArray *wordsOfLength;//array of arrays of strings, one sub array per word in hangman
@property (strong, nonatomic) NSDictionary *letterCounts;

@end

@implementation HMObject

- (NSArray *)words {
    return [self.hangman componentsSeparatedByString:WORD_SEPARATOR];
}

+ (NSString *)randomWord {
    NSArray *allWords = [self allWords];
    return allWords[rand()%allWords.count];
}

- (BOOL)hasLoaded {
    return !!_possibles;
}

#define LEXICON @"enable1.txt"
#define ALL_WORD_SEPARATOR @"\r\n"

- (void)loadWithCompletion:(void (^)(void))completion {
    [[[NSOperationQueue alloc] init] addOperation:[NSBlockOperation blockOperationWithBlock:^{
        [self possibles];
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
        allWords = [wordstxt componentsSeparatedByString:ALL_WORD_SEPARATOR];
    }
    return allWords;
}

static BOOL hangmanCouldBeWord(NSString *hangman, NSString *word, NSSet *alreadyGuessed, NSSet *knownIndices) {
    if (hangman.length!=word.length) {
        return NO;
    }
    if (alreadyGuessed.count) {
        for (int i=0; i<hangman.length; i++) {
            NSString *wordLetter = [word substringWithRange:NSMakeRange(i, 1)];
            if ([knownIndices containsObject:@(i)]) {
                NSString *hangmanLetter = [hangman substringWithRange:NSMakeRange(i, 1)];
                if (![hangmanLetter isEqual:wordLetter]) {
                    return NO;
                }
            } else if ([alreadyGuessed containsObject:wordLetter]) {
                return NO;
            }
        }
    }
    
    return YES;
}

@synthesize possibles=_possibles;
@synthesize allPossibleWords=_allPossibleWords;
@synthesize bestLetters=_bestLetters;

//recursive
- (NSArray *)phrasesStartingAtIndex:(int)index {
    NSArray *possiblesAtIndex = self.possibles[index];
    if (index==[self words].count-1) {
        return possiblesAtIndex;
    }
    NSArray *possibleFollowingPhrases = [self phrasesStartingAtIndex:index+1];
    NSMutableArray *possiblePhrases = [NSMutableArray array];
    for (NSString *possibleWord in possiblesAtIndex) {
        for (NSString *possibleFollowingPhrase in possibleFollowingPhrases) {
            [possiblePhrases addObject:[[possibleWord stringByAppendingString:WORD_SEPARATOR] stringByAppendingString:possibleFollowingPhrase]];
        }
    }
    return [possiblePhrases copy];
}

- (NSArray *)phrasePossibilities {
    if (!_phrasePossibilities) {
        _phrasePossibilities = [self phrasesStartingAtIndex:0];
    }
    return _phrasePossibilities;
}

- (NSArray *)possibles {
    if (!_possibles) {
        NSMutableArray *possiblesForWords = [NSMutableArray array];
        
        for (int i=0; i<self.words.count; i++) {
            NSMutableArray *forThisWord = [NSMutableArray array];
            
            NSArray *possiblesForWord = [self wordsOfLength][i];
            NSString *hangmanWord = [self words][i];
            
            NSMutableSet *knownIndices=[NSMutableSet setWithCapacity:hangmanWord.length];
            for (int i=0; i<hangmanWord.length; i++) {
                NSString *letter = [hangmanWord substringWithRange:NSMakeRange(i, 1)];
                if (![PLACEHOLDERS containsObject:letter] && ![WORD_SEPARATOR isEqualToString:letter]) {
                    [knownIndices addObject:@(i)];
                }
            }
            NSSet *indices = knownIndices.count?[knownIndices copy]:nil;
            
            for (NSString *word in possiblesForWord) {
                if (hangmanCouldBeWord(hangmanWord, word, self.guessedLetters, indices)) {
                    [forThisWord addObject:word];
                }
            }
            [possiblesForWords addObject:[forThisWord copy]];
        }
        _possibles = [possiblesForWords copy];
    }
    return _possibles;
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

/*
//all I want is the count
- (NSArray *)wordsContainingLetter:(NSString *)letter {
    NSMutableArray *words = [NSMutableArray array];
    for (NSString *word in [self words]) {
        if ([[word lowercaseString] rangeOfString:letter].length==1) {
            [words addObject:word];
        }
    }
    return [words copy];
}*/

- (int)countOfWordsContainingLetter:(NSString *)letter {
    int count = 0;
    for (NSString *word in [[self possibles] flattened]) {
        if ([word rangeOfString:letter].length==1) {
            count++;
        }
    }
    return count;
}

- (NSDictionary *)letterCounts {
    if (!_letterCounts) {
        NSMutableDictionary *counts = [NSMutableDictionary dictionaryWithCapacity:self.possibleLetters.count];
        for (NSString *letter in self.possibleLetters) {
            counts[letter]=@([self countOfWordsContainingLetter:letter]);
        }
        _letterCounts = [counts copy];
    }
    return _letterCounts;
}

- (NSArray *)bestLetters {
    if (!_bestLetters) {
        _bestLetters = [[[self possibleLetters] sortedArrayUsingComparator:^NSComparisonResult(id obj1, id obj2) {
            int obj1count = [self.letterCounts[obj1] intValue];
            int obj2count = [self.letterCounts[obj2] intValue];
            if (obj1count>obj2count) {
                return NSOrderedAscending;
            } else if (obj2count>obj1count) {
                return NSOrderedDescending;
            } else {
                return NSOrderedSame;
            }
        }] filteredArrayUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(id evaluatedObject, NSDictionary *bindings) {
            return [self.letterCounts[evaluatedObject] intValue]!=0;
        }]];
    }
    return _bestLetters;
}

- (int)percentForLetter:(NSString *)letter {
    int wordCount = [self.letterCounts[letter] intValue];
    return [self.possibles flattened].count?100*wordCount/[self.possibles flattened].count:0;
}

- (NSArray *)wordsOfLength:(int)length {
    NSArray *wordsOfLength;
    static NSMutableDictionary *wordsForLength;
    if (!wordsForLength) {
        wordsForLength = [NSMutableDictionary dictionary];
    }
    if (wordsForLength[@(length)]) {
        wordsOfLength = wordsForLength[@(length)];
    } else {
        NSMutableArray *words = [NSMutableArray array];
        for (NSString *word in [self.class allWords]) {
            if (word.length==length) {
                [words addObject:word];
            }
        }
        wordsOfLength=[words copy];
        wordsForLength[@(length)]=wordsOfLength;
    }
    return wordsOfLength;
}

- (NSArray *)wordsOfLength {
    if (!_wordsOfLength) {
        NSMutableArray *wordsOfLength = [NSMutableArray array];
        for (NSString *word in [self words]) {
            [wordsOfLength addObject:[self wordsOfLength:word.length]];
        }
        _wordsOfLength = [wordsOfLength copy];
    }
    return _wordsOfLength;
}

- (void)setHangman:(NSString *)hangman {
    if (hangman.length!=_hangman.length) {
        self.wordsOfLength=nil;
    }
    _hangman=hangman;
    _possibles=nil;
    _bestLetters=nil;
    self.possibleLetters=nil;
    self.letterCounts=nil;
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
    _possibles=nil;
    _bestLetters=nil;
    self.possibleLetters=nil;
    self.letterCounts=nil;
}   

@end
