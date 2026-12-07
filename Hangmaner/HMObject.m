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
@property (nonatomic) double allPhraseCount;

@property (strong, nonatomic) NSArray *previousPossibles;//if not nil and not equal to possibles, all changes have been restrictive and previouspossibles should be used instead of wordsOfLenths

@end

@implementation HMObject

#define SPECIAL_PHRASES @[@"deep thought", @"bare necessities", @"imagine", @"if only", @"would you believe", @"forty two", @"noises off", @"ladies and gentlemen", @"forgotten dreams", @"maple leaf rag", @"boldly go", @"white rabbit", @"share and enjoy", @"why not", @"flux capacitor", @"entertainer", @"chess mate", @"directive", @"battle school", @"quantum electrodynamics", @"screw gravity", @"global warming"]

+ (NSString *)randomSpecialPhrase {
    static NSArray *phrases;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        phrases = SPECIAL_PHRASES;
    });
    NSUInteger randomIndex = arc4random_uniform((uint32_t)phrases.count);
    return phrases[randomIndex];
}

+ (NSDictionary *)knownIndicesForWord:(NSString *)hangmanWord {
    if (!hangmanWord.length) {
        return nil;
    }
    static NSMutableDictionary *stored;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        stored = [NSMutableDictionary dictionary];
    });
    @synchronized(stored) {
        NSDictionary *cached = stored[hangmanWord];
        if (cached) {
            return cached;
        }
    }

    NSMutableDictionary *knownIndices = [NSMutableDictionary dictionaryWithCapacity:hangmanWord.length];
    for (NSUInteger i = 0; i < hangmanWord.length; i++) {
        NSString *letter = [hangmanWord substringWithRange:NSMakeRange(i, 1)];
        if (![PLACEHOLDER isEqualToString:letter] && ![WORD_SEPARATOR isEqualToString:letter]) {
            [knownIndices setObject:letter forKey:@(i)];
        }
    }
    NSDictionary *indices = knownIndices.count ? [knownIndices copy] : nil;
    if (indices) {
        @synchronized(stored) {
            stored[hangmanWord] = indices;
        }
    }
    return indices;
}

- (BOOL)solved {
    for (NSRange letterRange=NSMakeRange(0, 1); letterRange.location<self.hangman.length; letterRange.location++) {
        NSString *chr = [self.hangman substringWithRange:letterRange];
        if ([PLACEHOLDER isEqualToString:chr]) {
            return NO;
        }
    }
    return YES;
}

- (NSString *)bestLetter {
    //don't need to sort all of them, just find the best
    double highestLetterCount = 0;
    NSString *highestLetter;
    for (NSString *letter in [self possibleLetters]) {
        double letterCount = [self.letterCounts[letter] doubleValue];
        if (letterCount>highestLetterCount) {
            highestLetterCount=letterCount;
            highestLetter=letter;
        }
    }
    return highestLetter;
}

- (void)clearOutMemory {
    self.possibleLetters=nil;
    self.wordsOfLength=nil;
    self.letterCounts=nil;
    self.allPhraseCount=0;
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
    if (!allWords.count) {
        return @"";
    }
    return allWords[arc4random_uniform((uint32_t)allWords.count)];
}

- (BOOL)hasLoaded {
    return !!_possibles;
}

#define LEXICON @"enable1.txt"
#define ALL_WORD_SEPARATOR @"\r\n"

- (void)loadWithCompletion:(void (^)(void))completion {
    NSDate *startTime = [NSDate date];
    [[[NSOperationQueue alloc] init] addOperation:[NSBlockOperation blockOperationWithBlock:^{
        @autoreleasepool {
            [self possibles];
            [self bestLetters];
        }
        [[NSOperationQueue mainQueue] addOperationWithBlock:completion];
        NSLog(@"Hangman load time: %g", [[NSDate date] timeIntervalSinceDate:startTime]);
    }]];
}

+ (NSString *)placeholderWithLength:(int)length {
    NSMutableString *config = [NSMutableString stringWithCapacity:length];
    while (config.length<length) {
        [config appendString:PLACEHOLDER];
    }
    return [config copy];
}

+ (id)blankHangmanWithLetters:(int)letterCount {
    return [self hangmanWithConfiguration:[self placeholderWithLength:letterCount]];
}

+ (id)blankHangmanWithWordLetters:(NSString *)letters {
    NSArray *separated = [letters componentsSeparatedByCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    NSMutableArray *configs = [NSMutableArray array];
    for (NSString *num in separated) {
        int count = (int)[num integerValue];
        if (count > 0) {
            [configs addObject:[self placeholderWithLength:count]];
        }
    }
    return [self hangmanWithConfiguration:[configs componentsJoinedByString:WORD_SEPARATOR]];
}

+ (id)blankHangmanWithWords:(NSString *)words {
    NSArray *rawWords = [[words lowercaseString] componentsSeparatedByCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    NSMutableArray *cleanWords = [NSMutableArray arrayWithCapacity:rawWords.count];
    NSMutableArray *lengths = [NSMutableArray arrayWithCapacity:rawWords.count];
    for (NSString *word in rawWords) {
        if (word.length > 0) {
            [cleanWords addObject:word];
            [lengths addObject:[NSString stringWithFormat:@"%lu", (unsigned long)word.length]];
        }
    }
    HMObject *obj = [self blankHangmanWithWordLetters:[lengths componentsJoinedByString:WORD_SEPARATOR]];
    obj.knownSolution = [cleanWords componentsJoinedByString:WORD_SEPARATOR];
    return obj;
}

+ (id)hangmanWithConfiguration:(NSString *)config {
    NSArray *rawParts = [[config lowercaseString] componentsSeparatedByCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    NSMutableArray *cleanParts = [NSMutableArray arrayWithCapacity:rawParts.count];
    for (NSString *part in rawParts) {
        if (part.length > 0) {
            [cleanParts addObject:part];
        }
    }
    NSString *normalizedConfig = [cleanParts componentsJoinedByString:WORD_SEPARATOR];
    NSMutableSet *guesses = [NSMutableSet setWithCapacity:normalizedConfig.length];
    for (NSUInteger i = 0; i < normalizedConfig.length; i++) {
        NSString *letter = [normalizedConfig substringWithRange:NSMakeRange(i, 1)];
        if (![PLACEHOLDER isEqualToString:letter] && ![letter isEqualToString:WORD_SEPARATOR]) {
            [guesses addObject:letter];
        }
    }
    return [self hangmanWithConfiguration:normalizedConfig guessedLetters:[guesses copy]];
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
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSError *error = nil;
        NSString *path = [[NSBundle bundleForClass:self] pathForResource:@"enable1" ofType:@"txt"];
        if (!path) {
            path = [[[NSBundle mainBundle] bundlePath] stringByAppendingPathComponent:LEXICON];
        }
        NSString *wordstxt = [NSString stringWithContentsOfFile:path encoding:NSUTF8StringEncoding error:&error];
        if (error) {
            NSLog(@"error loading lexicon: %@", error);
        }
        allWords = wordstxt.length ? [wordstxt componentsSeparatedByString:ALL_WORD_SEPARATOR] : @[];
    });
    return allWords;
}

- (BOOL)hangman:(NSString *)hangman couldBeWord:(NSString *)word knownIndices:(NSDictionary *)knownIndices {
    NSSet *alreadyGuessed = _guessedLetters;
    if (!alreadyGuessed) {
        alreadyGuessed = [self guessedLetters];
    }
    
    if (word.length>1 && [alreadyGuessed containsObject:word]) {
        return NO;
    }
    if (hangman.length!=word.length) {
        return NO;
    }
    if (alreadyGuessed.count) {
        for (int i=0; i<hangman.length; i++) {
            NSString *wordLetter = [word substringWithRange:NSMakeRange(i, 1)];
            NSString *hangmanLetter = [knownIndices objectForKey:@(i)];
            //if hangmanletter is known, then check if it matches wordletter. if it doesn't, hangman cannot be word
            //also if wordletter has already been guessed, hangman cannot be word
            if ((hangmanLetter && ![wordLetter isEqualToString:hangmanLetter]) || (!hangmanLetter && [alreadyGuessed containsObject:wordLetter])) {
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
            
            if ([hangmanWord rangeOfString:PLACEHOLDER].length!=1) {//hangman word is known
                if ([possiblesForWord containsObject:hangmanWord]) {
                    [forThisWord addObject:hangmanWord];
                }//otherwise no possibles
            } else {
                NSDictionary *indices = [self.class knownIndicesForWord:hangmanWord];
                
                for (NSString *word in possiblesForWord) {
                    if ([self hangman:hangmanWord couldBeWord:word knownIndices:indices]) {
                        [forThisWord addObject:word];
                    }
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

+ (BOOL)words:(NSArray *)words sameLengthsAs:(NSArray *)otherWords {
    if (words.count!=otherWords.count) {
        return NO;
    }
    for (int i=0; i<words.count; i++) {
        if ([words[i] length]!=[otherWords[i] length]) {
            return NO;
        }
    }
    return YES;
}

- (BOOL)sameWordLengthsAsHangman:(HMObject *)hangman {
    return [self.class words:self.words sameLengthsAs:hangman.words];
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
//only call this once for each unguessed letter per guess
- (NSArray *)codesForWordsForLetter:(NSString *)letter {
    //changes self.possibles into array of arrays, each array with 2 numbers, one the number of possible words and the second the number of possible words containing the letter
    NSMutableArray *codes = [NSMutableArray array];
    for (NSArray *words in self.possibles) {
        if (words.count) {
            NSUInteger count = words.count;
            NSUInteger countWithLetter = [words countOfObjectsPassing:^BOOL(id object) {
                return [object rangeOfString:letter].length==1;
            }];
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
    if (!_allPhraseCount) {
        double count = 1;
        BOOL hasAnyPossibles = NO;
        for (NSArray *words in self.possibles) {
            if (words.count) {
                count *= words.count;
                hasAnyPossibles = YES;
            }
        }
        _allPhraseCount = hasAnyPossibles ? count : 0;
    }
    
    return _allPhraseCount;
}

- (int)percentForLetter:(NSString *)letter {
    double wordCount = [self.letterCounts[letter] doubleValue];
    double allPhraseCount = [self allPhraseCount];
    if (wordCount > allPhraseCount) {
        NSLog(@"not working");
    }
    return allPhraseCount ? MIN(100, (int)(100 * wordCount / allPhraseCount)) : 0;
}

- (NSArray *)wordsOfLength:(int)length {
    static NSMutableDictionary *wordsForLength;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        wordsForLength = [NSMutableDictionary dictionary];
    });
    @synchronized(wordsForLength) {
        NSArray *cached = wordsForLength[@(length)];
        if (cached) {
            return cached;
        }
    }
    NSMutableArray *words = [NSMutableArray array];
    NSArray *allWords = [self.class allWords];
    for (NSString *word in allWords) {
        if (word.length == (NSUInteger)length) {
            [words addObject:word];
        }
    }
    NSArray *result = [words copy];
    @synchronized(wordsForLength) {
        wordsForLength[@(length)] = result;
    }
    return result;
}

//array of array of words: possible words based on length or previous possibles, not necessarily completely going along with self.hangman
- (NSArray *)wordsOfLength {
    if (self.previousPossibles) {
        return self.previousPossibles;
    }
    if (!_wordsOfLength) {
        NSMutableArray *wordsOfLength = [NSMutableArray array];
        for (NSString *word in [self words]) {
            [wordsOfLength addObject:[self wordsOfLength:(int)word.length]];
        }
        _wordsOfLength = [wordsOfLength copy];
    }
    return _wordsOfLength;
}

- (BOOL)hangmanChangeIsRestrictive:(NSString *)newHangman {
    if (self.hangman.length != newHangman.length) {
        return NO;
    }
    //if knownSolution, always restrictive
    if (self.knownSolution) {
        return YES;
    }
    
    //known indices have not changed or have only been appended to
    for (NSRange letterRange=NSMakeRange(0, 1); letterRange.location<self.hangman.length; letterRange.location++) {
        NSString *hangmanLetter = [self.hangman substringWithRange:letterRange];
        NSString *newHangmanLetter = [newHangman substringWithRange:letterRange];
        if ([hangmanLetter isEqualToString:newHangmanLetter]) {
            ;//changing ha-- to han- is restrictive for h, a, and final -
        } else if ([hangmanLetter isEqualToString:PLACEHOLDER]) {
            ;//changing ---- to h--- is restrictive for first letter
            //if h was guessed, changing ---- to h--- is not restrictive
            if ([self.guessedLetters containsObject:newHangmanLetter]) {
                return NO;
            }
        } else {
            return NO;
        }
    }
    return YES;
}

- (void)setHangman:(NSString *)hangman {
    self.previousPossibles=nil;
    if (![self.class words:self.words sameLengthsAs:[hangman componentsSeparatedByString:WORD_SEPARATOR]]) {
        self.wordsOfLength=nil;
        self.possibleLetters=nil;
    } else if (_possibles&&[self hangmanChangeIsRestrictive:hangman]) {
        self.previousPossibles=_possibles;
    } else {
        self.possibleLetters = nil;
    }
    _hangman=hangman;
    _possibles=nil;
    _bestLetters=nil;
    self.possibleLetters=nil;
    self.letterCounts=nil;
    self.allPhraseCount=0;
}

@synthesize guessedLetters=_guessedLetters;

- (NSSet *)guessedLetters {
    if (!_guessedLetters) {
        _guessedLetters=[NSSet set];
    }
    return _guessedLetters;
}

- (void)setPreviousPossibles:(NSArray *)previousPossibles {
    _previousPossibles=previousPossibles;
}

- (void)setGuessedLetters:(NSSet *)guessedLetters {
    _guessedLetters=guessedLetters;
    //always restrictive
    if (_possibles) {
        self.previousPossibles=_possibles;
    }
    
    _possibles=nil;
    _bestLetters=nil;
    self.possibleLetters=nil;
    self.letterCounts=nil;
    self.allPhraseCount=0;
}

- (void)guessLetter:(NSString *)letter {
    if (self.knownSolution && letter.length==1) {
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
    NSString *normalized = [[phrase lowercaseString] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (!normalized.length) {
        HMObject *empty = [HMObject blankHangmanWithWords:@""];
        [empty guessLetter:IMPOSSIBLE_TO_SOLVE_LOGICALLY];
        return empty;
    }
    static NSMutableDictionary *stored;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        stored = [NSMutableDictionary dictionary];
    });
    @synchronized(stored) {
        HMObject *cached = stored[normalized];
        if (cached) {
            return cached;
        }
    }

    HMObject *hangman = [HMObject blankHangmanWithWords:normalized];
    @autoreleasepool {
        while (![hangman solved]) {
            NSString *letterGuessed = [hangman bestLetter];
            if (letterGuessed) {
                [hangman guessLetter:letterGuessed];
            } else {
                [hangman guessLetter:IMPOSSIBLE_TO_SOLVE_LOGICALLY];
                @synchronized(stored) {
                    stored[normalized] = hangman;
                }
                return hangman;
            }
        }
    }

    @synchronized(stored) {
        stored[normalized] = hangman;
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
