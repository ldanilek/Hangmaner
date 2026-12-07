//
//  HangmanerTests.m
//  HangmanerTests
//
//  Created by Lee Danilek on 6/15/13.
//  Copyright (c) 2013 Ship Shape. All rights reserved.
//

#import "HangmanerTests.h"
#import "HMObject.h"
#import "HMSettings.h"

@interface HMObject (Testing)
- (BOOL)hangmanChangeIsRestrictive:(NSString *)newHangman;
@end

@implementation HangmanerTests

- (void)testWordLettersGuessedWrong {
    NSUInteger wrong = [HMObject wrongGuessesWhenLogicallySolvingForPhrase:@"super"];
    XCTAssertEqual(wrong, 4, @"four wrong guesses");
    wrong = [HMObject wrongGuessesWhenLogicallySolvingForPhrase:@"back to the future"];
    XCTAssertEqual(wrong, 5, @"5");
    wrong = [HMObject wrongGuessesWhenLogicallySolvingForPhrase:@"zill"];
    XCTAssertEqual(wrong, 19, @"don't panic");
}

- (void)testPar {
    NSUInteger par = [HMObject parForPhrase:@"nonmanagement glutinously sleddings intercut placarding accessible mentioned voyeuristically"];
    XCTAssertEqual(par, 18, @"minimum to guess all letters in this phrase is 18");
}

- (void)testLongestWord {
    NSString *longest = nil;
    for (NSString *word in [HMObject allWords]) {
        if (word.length > longest.length) {
            longest = word;
        }
    }
    XCTAssertNotNil(longest, @"Dictionary should contain words");
    XCTAssertGreaterThan(longest.length, (NSUInteger)0, @"Longest word should be non-empty");
}

- (void)testZeroPossiblePhrasesReturnsZeroCount {
    HMObject *hangman = [HMObject hangmanWithConfiguration:@"zzzzzz"];
    XCTestExpectation *loaded = [self expectationWithDescription:@"Loaded impossible hangman"];
    [hangman loadWithCompletion:^{
        [loaded fulfill];
    }];
    [self waitForExpectationsWithTimeout:10.0 handler:nil];
    XCTAssertEqual([hangman allPhraseCount], 0.0, @"Impossible word should report 0 possible phrases");
}

- (void)testPercentForLetterClampedTo100 {
    HMObject *hangman = [HMObject hangmanWithConfiguration:@"qu---"];
    XCTestExpectation *loaded = [self expectationWithDescription:@"Loaded qu--- hangman"];
    [hangman loadWithCompletion:^{
        [loaded fulfill];
    }];
    [self waitForExpectationsWithTimeout:10.0 handler:nil];
    for (NSString *letter in @[@"a", @"e", @"i", @"o", @"u", @"q"]) {
        int pct = [hangman percentForLetter:letter];
        XCTAssertGreaterThanOrEqual(pct, 0);
        XCTAssertLessThanOrEqual(pct, 100);
    }
}

- (void)testBlankHangmanWithWordLettersIgnoresExtraWhitespaceAndInvalidCounts {
    HMObject *hangman = [HMObject blankHangmanWithWordLetters:@"  4   0 -2  3  "];
    XCTAssertEqualObjects(hangman.hangman, @"---- ---");
    XCTAssertEqual(hangman.words.count, (NSUInteger)2);
}

- (void)testBlankHangmanWithWordsNormalizesCaseAndWhitespace {
    HMObject *hangman = [HMObject blankHangmanWithWords:@"  Hello   WORLD "];
    XCTAssertEqualObjects(hangman.hangman, @"----- -----");
    XCTAssertEqualObjects(hangman.knownSolution, @"hello world");
    [hangman guessLetter:@"h"];
    XCTAssertEqualObjects(hangman.hangman, @"h---- -----");
    XCTAssertTrue([hangman.lettersGuessedRight containsObject:@"h"]);
    [hangman guessLetter:@"z"];
    XCTAssertTrue([hangman.lettersGuessedWrong containsObject:@"z"]);
}

- (void)testHangmanWithConfigurationNormalizesInput {
    HMObject *hangman = [HMObject hangmanWithConfiguration:@"  H--LO   W-RLD  "];
    XCTAssertEqualObjects(hangman.hangman, @"h--lo w-rld");
    XCTAssertEqual(hangman.words.count, (NSUInteger)2);
}

- (void)testHangmanChangeIsRestrictiveRejectsLengthMismatch {
    HMObject *hangman = [HMObject blankHangmanWithWordLetters:@"4"];
    XCTAssertFalse([hangman hangmanChangeIsRestrictive:@"-----"]);
    XCTAssertTrue([hangman hangmanChangeIsRestrictive:@"a---"]);
}

- (void)testRandomWordAndSpecialPhraseNonEmpty {
    NSString *word = [HMObject randomWord];
    XCTAssertGreaterThan(word.length, (NSUInteger)0);
    NSString *phrase = [HMObject randomSpecialPhrase];
    XCTAssertGreaterThan(phrase.length, (NSUInteger)0);
}

- (void)testSettingsPersistence {
    BOOL originalStats = [HMSettings displayStats];
    HMKeyboardLayout originalLayout = [HMSettings keyboardLayout];

    XCTAssertTrue([HMSettings setDisplayStats:!originalStats]);
    XCTAssertEqual([HMSettings displayStats], !originalStats);

    XCTAssertTrue([HMSettings setKeyboardLayout:HMKeyboardDvorak]);
    XCTAssertEqual([HMSettings keyboardLayout], HMKeyboardDvorak);

    // Restore original values
    XCTAssertTrue([HMSettings setDisplayStats:originalStats]);
    XCTAssertTrue([HMSettings setKeyboardLayout:originalLayout]);
}

@end
