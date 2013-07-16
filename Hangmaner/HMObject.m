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

- (BOOL)solved {
    for (NSRange letterRange=NSMakeRange(0, 1); letterRange.location<self.hangman.length; letterRange.location++) {
        NSString *chr = [self.hangman substringWithRange:letterRange];
        if ([PLACEHOLDERS containsObject:chr]) {
            return NO;
        }
    }
    return YES;
}

- (NSString *)bestLetter {
    if (self.bestLetters.count) {
        return self.bestLetters[0];
    }
    return nil;
}

- (void)clearOutMemory {
    self.possibleLetters=nil;
    self.wordsOfLength=nil;
    self.letterCounts=nil;
    _possibles=nil;
    _bestLetters=nil;
}

- (NSSet *)justGuessedLetters {
    return [self.guessedLetters filteredSetUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(id evaluatedObject, NSDictionary *bindings) {
        return [evaluatedObject length]==1;
    }]];
}

- (NSSet *)impossibleWords {
    return [self.guessedLetters filteredSetUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(id evaluatedObject, NSDictionary *bindings) {
        return [evaluatedObject length]>1;
    }]];
}

- (id)copyWithZone:(NSZone *)zone {
    HMObject *object = [HMObject hangmanWithConfiguration:self.hangman guessedLetters:self.guessedLetters knownSolution:self.knownSolution];
    return object;
}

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

+ (NSString *)placeholderWithLength:(int)length {
    NSMutableString *config = [NSMutableString stringWithCapacity:length];
    while (config.length<length) {
        [config appendString:DEFAULT_PLACEHOLDER];
    }
    return [config copy];
}

+ (id)blankHangmanWithLetters:(int)letterCount {
    return [self hangmanWithConfiguration:[self placeholderWithLength:letterCount]];
}

+ (id)blankHangmanWithWordLetters:(NSString *)letters {
    NSArray *separated = [letters componentsSeparatedByString:WORD_SEPARATOR];
    NSMutableArray *configs = [NSMutableArray array];
    for (NSString *num in separated) {
        [configs addObject:[self placeholderWithLength:[num integerValue]]];
    }
    return [self hangmanWithConfiguration:[configs componentsJoinedByString:WORD_SEPARATOR]];
}

+ (id)blankHangmanWithWords:(NSString *)words {
    NSMutableString *config = [NSMutableString string];
    NSArray *allwords =[words componentsSeparatedByString:WORD_SEPARATOR];
    for (NSString *word in allwords) {
        [config appendString:[NSString stringWithFormat:@"%d", word.length]];
        if (word!=[allwords lastObject]) {
            [config appendString:WORD_SEPARATOR];
        }
    }
    HMObject *obj = [self blankHangmanWithWordLetters:config];
    obj.knownSolution=words;
    return obj;
}

+ (id)hangmanWithConfiguration:(NSString *)config {
    NSMutableSet *guesses = [NSMutableSet setWithCapacity:config.length];
    for (int i = 0; i<config.length; i++) {
        NSString *letter = [config substringWithRange:NSMakeRange(i, 1)];
        if (![PLACEHOLDERS containsObject:letter] && ![letter isEqualToString:WORD_SEPARATOR]) {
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

+ (id)hangmanWithConfiguration:(NSString *)config guessedLetters:(NSSet *)guessedLetters knownSolution:(NSString *)solution {
    HMObject *hangman = [[self alloc] init];
    hangman.hangman=config;
    hangman.guessedLetters=guessedLetters;
    hangman.knownSolution=solution;
    return hangman;
}

+ (id)randomWithWordCount:(int)wordCount {
    NSMutableString *words = [NSMutableString string];
    for (int n=1; n<=wordCount; n++) {
        [words appendString:[self randomWord]];
        if (n!=wordCount) {
            [words appendString:WORD_SEPARATOR];
        }
    }
    return [self blankHangmanWithWords:words];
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
    if (word.length>1 && [alreadyGuessed containsObject:word]) {
        return NO;
    }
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
@synthesize bestLetters=_bestLetters;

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

+ (NSMutableArray *)mutableLetters {
    return [NSMutableArray arrayWithObjects:@"a", @"b",@"c",@"d",@"e",@"f",@"g",@"h",@"i",@"j",@"k",@"l",@"m",@"n",@"o",@"p",@"q",@"r",@"s",@"t",@"u",@"v",@"w",@"x",@"y",@"z", nil];
}

- (NSSet *)lettersGuessedWrong {
    return [self.guessedLetters filteredSetUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(id evaluatedObject, NSDictionary *bindings) {
        return [self.hangman rangeOfString:evaluatedObject].length!=1;
    }]];
}

- (NSSet *)lettersGuessedRight {
    return [self.guessedLetters filteredSetUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(id evaluatedObject, NSDictionary *bindings) {
        return [self.hangman rangeOfString:evaluatedObject].length==1;
    }]];
}

- (NSArray *)possibleLetters {
    if (!_possibleLetters) {
        NSMutableArray *letters = [self.class mutableLetters];
        for (int i = 25; i>=0; i--) {
            if ([self.guessedLetters containsObject:letters[i]]) {
                [letters removeObjectAtIndex:i];
            }
        }
        _possibleLetters = [letters copy];
    }
    return _possibleLetters;
}

- (BOOL)sameWordLengthsAsHangman:(HMObject *)hangman {
    if (self.words.count!=hangman.words.count) {
        return NO;
    }
    for (int i=0; i<self.words.count; i++) {
        if ([self.words[i] length]!=[hangman.words[i] length]) {
            return NO;
        }
    }
    return YES;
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



//for example, possibles of [[aa,ab,cd,dn],[ia,bc,an]] for letter 'a' would have codes [[4 (number of words in 0th possible),3 (number of words in 0th possible with a)],[3,2]]
//subarrays are mutable
- (NSArray *)codesForWordsForLetter:(NSString *)letter {
    //changes self.possibles into array of arrays, each array with 2 numbers, one the number of possible words and the second the number of possible words containing the letter
    NSMutableArray *codes = [NSMutableArray array];
    for (NSArray *words in self.possibles) {
        if (words.count) {
            NSUInteger count = words.count;
            NSUInteger countWithLetter = [words filteredArrayUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(id evaluatedObject, NSDictionary *bindings) {
                return [evaluatedObject rangeOfString:letter].length==1;
            }]].count;
            [codes addObject:[@[@(count),@(countWithLetter)] mutableCopy]];
        }
        
    }
    return [codes copy];
}
/*
//recursive
//really slow
- (NSUInteger)countOfPhrasesWithLetter:(NSString *)letter inWords:(NSArray *)possibles {
    NSUInteger count = 0;
    if (possibles.count<1) {
        return 0;
    }
    NSArray *words = possibles[0];
    NSArray *newPossibles = [possibles subarrayWithRange:NSMakeRange(1, possibles.count-1)];
    for (NSString *word in words) {
        if ([word rangeOfString:letter].length==1) {
            NSUInteger multiplied = 1;
            for (NSArray *wordList in newPossibles) {
                multiplied*=wordList.count;
            }
            count+=multiplied;
        } else {
            count+=[self countOfPhrasesWithLetter:letter inWords:newPossibles];
        }
    }
    return count;
}*/

/*
//recursive
//really slow
- (NSArray *)phrasesStartingAtIndex:(int)index maxIndex:(int)maxIndex {
    NSArray *possiblesAtIndex = self.possibles[index];
    if (index==maxIndex) {
        return possiblesAtIndex;
    }
    NSArray *possibleFollowingPhrases = [self phrasesStartingAtIndex:index+1 maxIndex:maxIndex];
    NSMutableArray *possiblePhrases = [NSMutableArray array];
    for (NSString *possibleWord in possiblesAtIndex) {
        for (NSString *possibleFollowingPhrase in possibleFollowingPhrases) {
            [possiblePhrases addObject:[[possibleWord stringByAppendingString:WORD_SEPARATOR] stringByAppendingString:possibleFollowingPhrase]];
        }
    }
    return [possiblePhrases copy];
}*/

//actually phrases
- (double)countOfWordsContainingLetter:(NSString *)letter {
    double count = 0;
    NSArray *codes = [self codesForWordsForLetter:letter];
    for (int i=0; i<codes.count; i++) {
        double countContainingLetter = [codes[i][1] doubleValue];
        
        for (int j=0; j<codes.count; j++) {
            if (j!=i) {
                double other = [codes[j][0] doubleValue];
                countContainingLetter *= other;
            }
        }
        count+=countContainingLetter;
        
        codes[i][0]=@([codes[i][0] unsignedIntegerValue] - [codes[i][1] unsignedIntegerValue]);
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
            double obj1count = [self.letterCounts[obj1] doubleValue];
            double obj2count = [self.letterCounts[obj2] doubleValue];
            if (obj1count>obj2count) {
                return NSOrderedAscending;
            } else if (obj2count>obj1count) {
                return NSOrderedDescending;
            } else {
                return NSOrderedSame;
            }
        }] filteredArrayUsingPredicate:[NSPredicate predicateWithBlock:^BOOL(id evaluatedObject, NSDictionary *bindings) {
            return [self.letterCounts[evaluatedObject] doubleValue]!=0;
        }]];
    }
    return _bestLetters;
}

- (double)allPhraseCount {
    double count = 1;
    for (NSArray *words in self.possibles) {
        if (words.count) count *= words.count;
    }
    return count;
}

- (int)percentForLetter:(NSString *)letter {
    double wordCount = [self.letterCounts[letter] doubleValue];
    double allPhraseCount = [self allPhraseCount];
    return allPhraseCount?MIN(101,100*wordCount/allPhraseCount):0;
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
        NSArray *allWords = [self.class allWords];
        for (NSString *word in allWords) {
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

- (void)guessLetter:(NSString *)letter {
    if (self.knownSolution) {
        NSString *currentHangmanText = [self hangman];
        for (NSRange letterChecking = NSMakeRange(0, 1); letterChecking.location<self.knownSolution.length; letterChecking.location++) {
            NSString *letterChecked = [self.knownSolution substringWithRange:letterChecking];
            if ([letterChecked isEqualToString:letter]) {
                currentHangmanText = [currentHangmanText stringByReplacingCharactersInRange:letterChecking withString:letter];
            }
        }
        self.hangman=currentHangmanText;
    }
    self.guessedLetters=[self.guessedLetters setByAddingObject:letter];
}

#define IMPOSSIBLE_TO_SOLVE_LOGICALLY @"impossible"

+ (HMObject *)logicallySolveForPhrase:(NSString *)phrase {
    HMObject *hangman = [HMObject blankHangmanWithWords:phrase];
    while (![hangman solved]) {
        NSString *letterGuessed = [hangman bestLetter];
        if (letterGuessed) {
            [hangman guessLetter:letterGuessed];
        } else {
            [hangman guessLetter:IMPOSSIBLE_TO_SOLVE_LOGICALLY];
        }
    }
    return hangman;
}

+ (NSUInteger)wrongGuessesWhenLogicallySolvingForPhrase:(NSString *)phrase {
    HMObject *hangman = [self logicallySolveForPhrase:phrase];
    if ([hangman.guessedLetters containsObject:IMPOSSIBLE_TO_SOLVE_LOGICALLY]) {
        return NSUIntegerMax;
    }
    return hangman.lettersGuessedWrong.count;
}

+ (NSUInteger)parForPhrase:(NSString *)phrase {
    HMObject *hangman = [self logicallySolveForPhrase:phrase];
    if ([hangman.guessedLetters containsObject:IMPOSSIBLE_TO_SOLVE_LOGICALLY]) {
        return NSUIntegerMax;
    }
    return hangman.guessedLetters.count;
}

- (NSString *)description {
    return [NSString stringWithFormat:@"Hangman: %@\nGuessed Letters: %@",self.hangman,self.guessedLetters];
}

@end
