//
//  HangmanerUITests.m
//  HangmanerUITests
//
//  UI tests for Hangmaner covering main game screen, custom/computer new game flows,
//  keyboard guessing, Settings, and About.
//

#import <XCTest/XCTest.h>

@interface HangmanerUITests : XCTestCase
@property (nonatomic, strong) XCUIApplication *app;
@end

@implementation HangmanerUITests

- (void)setUp {
    [super setUp];
    self.continueAfterFailure = NO;
    self.app = [[XCUIApplication alloc] init];
    [self.app launch];
}

- (XCUIElement *)hangmanLabelElement {
    return [self.app descendantsMatchingType:XCUIElementTypeAny][@"hangmanLabel"];
}

- (void)testMainScreenLaunchesWithKeyboardAndControls {
    XCTAssertTrue([self.app.navigationBars.firstMatch waitForExistenceWithTimeout:5.0]);
    XCTAssertTrue(self.app.buttons[@"New Game"].exists);
    XCTAssertTrue(self.app.buttons[@"Settings"].exists);
    XCTAssertTrue([self.app.otherElements[@"hangmanKeyboard"] waitForExistenceWithTimeout:5.0]);
    XCTAssertTrue([[self hangmanLabelElement] waitForExistenceWithTimeout:5.0]);
}

- (void)testStartCustomGameAndGuessLetters {
    [self.app.buttons[@"New Game"] tap];

    XCUIElement *segmentedControl = self.app.segmentedControls[@"whoThinksSegmentedControl"];
    XCTAssertTrue([segmentedControl waitForExistenceWithTimeout:5.0]);
    [segmentedControl.buttons[@"Me"] tap];

    XCUIElement *customField = self.app.textFields[@"customWordField"];
    XCTAssertTrue([customField waitForExistenceWithTimeout:5.0]);
    [customField tap];
    [customField typeText:@"cat"];

    [self.app.navigationBars[@"New Game"].buttons[@"Done"] tap];

    XCUIElement *hangmanLabel = [self hangmanLabelElement];
    XCTAssertTrue([hangmanLabel waitForExistenceWithTimeout:5.0]);
    XCTAssertEqualObjects(hangmanLabel.label, @"---");

    // Tap 'C', 'A', 'T' on the custom keyboard
    XCUIElement *keyC = self.app.staticTexts[@"key_C"];
    XCTAssertTrue([keyC waitForExistenceWithTimeout:5.0]);
    [keyC tap];
    XCTAssertEqualObjects(hangmanLabel.label, @"c--");

    [self.app.staticTexts[@"key_A"] tap];
    XCTAssertEqualObjects(hangmanLabel.label, @"ca-");

    [self.app.staticTexts[@"key_T"] tap];
    XCTAssertEqualObjects(hangmanLabel.label, @"cat");
}

- (void)testStartComputerGame {
    [self.app.buttons[@"New Game"] tap];

    XCUIElement *segmentedControl = self.app.segmentedControls[@"whoThinksSegmentedControl"];
    XCTAssertTrue([segmentedControl waitForExistenceWithTimeout:5.0]);
    [segmentedControl.buttons[@"Computer"] tap];

    XCUIElement *playButton = self.app.buttons[@"Play"];
    XCTAssertTrue([playButton waitForExistenceWithTimeout:5.0]);
    [playButton tap];

    XCUIElement *computerTable = self.app.tables[@"computerWordsTableView"];
    XCTAssertTrue([computerTable waitForExistenceWithTimeout:5.0]);
    XCTAssertGreaterThan(computerTable.cells.count, (NSUInteger)0);
}

- (void)testSettingsToggleAndDismiss {
    [self.app.buttons[@"Settings"] tap];

    XCUIElement *statsSwitch = self.app.switches[@"displayStatsSwitch"];
    XCTAssertTrue([statsSwitch waitForExistenceWithTimeout:5.0]);
    id initialValue = statsSwitch.value;
    [statsSwitch tap];
    XCTAssertNotEqualObjects(statsSwitch.value, initialValue);
    // Toggle back to keep settings clean
    [statsSwitch tap];

    [self.app.navigationBars[@"Settings"].buttons[@"Back"] tap];
    XCTAssertTrue([self.app.buttons[@"New Game"] waitForExistenceWithTimeout:5.0]);
}

- (void)testAboutScreenOpensAndDismisses {
    XCUIElement *infoButton = self.app.buttons[@"More Info"];
    XCTAssertTrue([infoButton waitForExistenceWithTimeout:5.0]);
    [infoButton tap];

    XCUIElement *aboutText = self.app.textViews[@"aboutTextView"];
    XCTAssertTrue([aboutText waitForExistenceWithTimeout:5.0]);

    [self.app.navigationBars[@"About"].buttons[@"Back"] tap];
    XCTAssertTrue([self.app.buttons[@"New Game"] waitForExistenceWithTimeout:5.0]);
}

@end
