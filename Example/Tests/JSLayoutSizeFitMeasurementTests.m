//
//  JSLayoutSizeFitMeasurementTests.m
//  JSLayoutSizeFitExampleTests
//
//  Created by jiasong on 2026/12/16.
//

#import <UIKit/UIKit.h>
#import <XCTest/XCTest.h>
#import <JSLayoutSizeFit/JSLayoutSizeFit.h>
#import <JSLayoutSizeFit/UITableView+JSLayoutSizeFit.h>
#import <JSLayoutSizeFit/UICollectionView+JSLayoutSizeFit.h>

static NSUInteger JSLayoutSizeFitTestsReusableViewSizeThatFitsCount = 0;
static NSUInteger JSLayoutSizeFitTestsCellSizeThatFitsCount = 0;

#pragma mark - 固定尺寸测试 View

@interface JSLayoutSizeFitTestsFixedSizeReusableView : UICollectionReusableView

@end

@implementation JSLayoutSizeFitTestsFixedSizeReusableView

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        self.js_useFrameLayout = YES;
    }
    return self;
}

- (CGSize)sizeThatFits:(CGSize)size {
    JSLayoutSizeFitTestsReusableViewSizeThatFitsCount += 1;
    return CGSizeMake(size.width, 44);
}

+ (void)resetSizeThatFitsCount {
    JSLayoutSizeFitTestsReusableViewSizeThatFitsCount = 0;
}

+ (NSUInteger)sizeThatFitsCount {
    return JSLayoutSizeFitTestsReusableViewSizeThatFitsCount;
}

@end

@interface JSLayoutSizeFitTestsFixedSizeTableViewCell : UITableViewCell

@end

@implementation JSLayoutSizeFitTestsFixedSizeTableViewCell

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        self.js_useFrameLayout = YES;
    }
    return self;
}

- (CGSize)sizeThatFits:(CGSize)size {
    JSLayoutSizeFitTestsCellSizeThatFitsCount += 1;
    return CGSizeMake(size.width, 60);
}

+ (void)resetSizeThatFitsCount {
    JSLayoutSizeFitTestsCellSizeThatFitsCount = 0;
}

+ (NSUInteger)sizeThatFitsCount {
    return JSLayoutSizeFitTestsCellSizeThatFitsCount;
}

@end

#pragma mark - 用例

@interface JSLayoutSizeFitMeasurementTests : XCTestCase

@end

@implementation JSLayoutSizeFitMeasurementTests

- (void)setUp {
    [super setUp];
    [JSLayoutSizeFitTestsFixedSizeReusableView resetSizeThatFitsCount];
    [JSLayoutSizeFitTestsFixedSizeTableViewCell resetSizeThatFitsCount];
}

#pragma mark - Helpers

- (UICollectionView *)newCollectionView {
    return [[UICollectionView alloc] initWithFrame:CGRectMake(0, 0, 390, 800) collectionViewLayout:[[UICollectionViewFlowLayout alloc] init]];
}

- (UITableView *)newTableView {
    UITableView *tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 0, 390, 800) style:UITableViewStylePlain];
    tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    return tableView;
}

- (CGSize)measureCollectionView:(UICollectionView *)collectionView key:(nullable id<NSCopying>)key configurationCount:(NSUInteger *)configurationCount {
    return [collectionView js_fittingSizeForReusableViewClass:[JSLayoutSizeFitTestsFixedSizeReusableView class] contentWidth:100 cacheByKey:key configuration:^(__kindof UICollectionReusableView *reusableView) {
        if (configurationCount != NULL) {
            *configurationCount += 1;
        }
    }];
}

- (CGFloat)measureTableView:(UITableView *)tableView key:(nullable id<NSCopying>)key configurationCount:(NSUInteger *)configurationCount {
    return [tableView js_fittingHeightForCellClass:[JSLayoutSizeFitTestsFixedSizeTableViewCell class] cacheByKey:key configuration:^(__kindof UITableViewCell *cell) {
        if (configurationCount != NULL) {
            *configurationCount += 1;
        }
    }];
}

#pragma mark - UICollectionView

- (void)testCollectionViewMeasuresOncePerKey {
    UICollectionView *collectionView = [self newCollectionView];
    NSUInteger configurationCount = 0;
    CGSize size = [self measureCollectionView:collectionView key:@"k" configurationCount:&configurationCount];
    XCTAssertEqualWithAccuracy(size.width, 100.0, 0.001);
    XCTAssertEqualWithAccuracy(size.height, 44.0, 0.001);
    XCTAssertGreaterThanOrEqual([JSLayoutSizeFitTestsFixedSizeReusableView sizeThatFitsCount], (NSUInteger)1);
    XCTAssertEqual(configurationCount, (NSUInteger)1);
    XCTAssertTrue(([collectionView js_containsCacheKey:@"k"]));

    NSUInteger sizeThatFitsCountAfterFirst = [JSLayoutSizeFitTestsFixedSizeReusableView sizeThatFitsCount];
    CGSize sizeAgain = [self measureCollectionView:collectionView key:@"k" configurationCount:&configurationCount];
    XCTAssertEqualWithAccuracy(sizeAgain.width, size.width, 0.001);
    XCTAssertEqualWithAccuracy(sizeAgain.height, size.height, 0.001);
    XCTAssertEqual([JSLayoutSizeFitTestsFixedSizeReusableView sizeThatFitsCount], sizeThatFitsCountAfterFirst);
    XCTAssertEqual(configurationCount, (NSUInteger)1);
}

- (void)testCollectionViewRemeasuresAfterInvalidatingKey {
    UICollectionView *collectionView = [self newCollectionView];
    NSUInteger configurationCount = 0;
    [self measureCollectionView:collectionView key:@"k" configurationCount:&configurationCount];
    NSUInteger sizeThatFitsCountAfterFirst = [JSLayoutSizeFitTestsFixedSizeReusableView sizeThatFitsCount];

    [collectionView js_invalidateFittingSizeForCacheKey:@"k"];
    XCTAssertFalse(([collectionView js_containsCacheKey:@"k"]));

    CGSize remeasured = [self measureCollectionView:collectionView key:@"k" configurationCount:&configurationCount];
    XCTAssertEqualWithAccuracy(remeasured.width, 100.0, 0.001);
    XCTAssertEqualWithAccuracy(remeasured.height, 44.0, 0.001);
    XCTAssertGreaterThan([JSLayoutSizeFitTestsFixedSizeReusableView sizeThatFitsCount], sizeThatFitsCountAfterFirst);
    XCTAssertEqual(configurationCount, (NSUInteger)2);
}

- (void)testCollectionViewRemeasuresAfterInvalidatingAll {
    UICollectionView *collectionView = [self newCollectionView];
    NSUInteger configurationCount = 0;
    [self measureCollectionView:collectionView key:@"k" configurationCount:&configurationCount];
    NSUInteger sizeThatFitsCountAfterFirst = [JSLayoutSizeFitTestsFixedSizeReusableView sizeThatFitsCount];

    [collectionView js_invalidateAllFittingSize];
    XCTAssertFalse(([collectionView js_containsCacheKey:@"k"]));

    CGSize remeasured = [self measureCollectionView:collectionView key:@"k" configurationCount:&configurationCount];
    XCTAssertEqualWithAccuracy(remeasured.width, 100.0, 0.001);
    XCTAssertEqualWithAccuracy(remeasured.height, 44.0, 0.001);
    XCTAssertGreaterThan([JSLayoutSizeFitTestsFixedSizeReusableView sizeThatFitsCount], sizeThatFitsCountAfterFirst);
    XCTAssertEqual(configurationCount, (NSUInteger)2);
}

- (void)testCollectionViewWithoutKeyAlwaysMeasures {
    UICollectionView *collectionView = [self newCollectionView];
    NSUInteger configurationCount = 0;
    [self measureCollectionView:collectionView key:nil configurationCount:&configurationCount];
    NSUInteger sizeThatFitsCountAfterFirst = [JSLayoutSizeFitTestsFixedSizeReusableView sizeThatFitsCount];

    NSUInteger configurationCountSecond = 0;
    [self measureCollectionView:collectionView key:nil configurationCount:&configurationCountSecond];
    XCTAssertGreaterThan([JSLayoutSizeFitTestsFixedSizeReusableView sizeThatFitsCount], sizeThatFitsCountAfterFirst);
    XCTAssertEqual(configurationCountSecond, (NSUInteger)1);

    JSLayoutSizeFitCacheBuilder *cache = (JSLayoutSizeFitCacheBuilder *)collectionView.js_fittingSizeCache;
    XCTAssertEqual(cache.cachedValueCount, 0u);
}

- (void)testCollectionViewReturnsPresetFittingSizeWithoutMeasuring {
    UICollectionView *collectionView = [self newCollectionView];
    [collectionView js_setFittingSize:CGSizeMake(123, 45) forCacheKey:@"k"];
    CGSize preset = [collectionView js_fittingSizeForCacheKey:@"k"];
    XCTAssertEqualWithAccuracy(preset.width, 123.0, 0.001);
    XCTAssertEqualWithAccuracy(preset.height, 45.0, 0.001);

    NSUInteger configurationCount = 0;
    CGSize size = [self measureCollectionView:collectionView key:@"k" configurationCount:&configurationCount];
    XCTAssertEqualWithAccuracy(size.width, 123.0, 0.001);
    XCTAssertEqualWithAccuracy(size.height, 45.0, 0.001);
    XCTAssertEqual([JSLayoutSizeFitTestsFixedSizeReusableView sizeThatFitsCount], (NSUInteger)0);
    XCTAssertEqual(configurationCount, (NSUInteger)0);
}

- (void)testTemplateViewIsReusedAcrossKeys {
    UICollectionView *collectionView = [self newCollectionView];
    __block UICollectionReusableView *view1 = nil;
    __block UICollectionReusableView *view2 = nil;
    [collectionView js_fittingSizeForReusableViewClass:[JSLayoutSizeFitTestsFixedSizeReusableView class] contentWidth:100 cacheByKey:@"k1" configuration:^(__kindof UICollectionReusableView *reusableView) {
        view1 = reusableView;
    }];
    [collectionView js_fittingSizeForReusableViewClass:[JSLayoutSizeFitTestsFixedSizeReusableView class] contentWidth:100 cacheByKey:@"k2" configuration:^(__kindof UICollectionReusableView *reusableView) {
        view2 = reusableView;
    }];
    XCTAssertNotNil(view1);
    XCTAssertNotNil(view2);
    XCTAssertTrue((view1 == view2));
}

#pragma mark - UITableView

- (void)testTableViewHeightMeasuredOncePerKey {
    UITableView *tableView = [self newTableView];
    NSUInteger configurationCount = 0;
    CGFloat height = [self measureTableView:tableView key:@"k" configurationCount:&configurationCount];
    XCTAssertEqualWithAccuracy(height, 60.0, 0.001);
    XCTAssertGreaterThanOrEqual([JSLayoutSizeFitTestsFixedSizeTableViewCell sizeThatFitsCount], (NSUInteger)1);
    XCTAssertEqual(configurationCount, (NSUInteger)1);
    XCTAssertTrue(([tableView js_containsCacheKey:@"k"]));

    NSUInteger sizeThatFitsCountAfterFirst = [JSLayoutSizeFitTestsFixedSizeTableViewCell sizeThatFitsCount];
    CGFloat heightAgain = [self measureTableView:tableView key:@"k" configurationCount:&configurationCount];
    XCTAssertEqualWithAccuracy(heightAgain, 60.0, 0.001);
    XCTAssertEqual([JSLayoutSizeFitTestsFixedSizeTableViewCell sizeThatFitsCount], sizeThatFitsCountAfterFirst);
    XCTAssertEqual(configurationCount, (NSUInteger)1);
}

- (void)testTableViewReturnsPresetHeightWithoutMeasuring {
    UITableView *tableView = [self newTableView];
    [tableView js_setFittingHeight:77 forCacheKey:@"k"];
    XCTAssertEqualWithAccuracy([tableView js_fittingHeightForCacheKey:@"k"], 77.0, 0.001);

    NSUInteger configurationCount = 0;
    CGFloat height = [self measureTableView:tableView key:@"k" configurationCount:&configurationCount];
    XCTAssertEqualWithAccuracy(height, 77.0, 0.001);
    XCTAssertEqual([JSLayoutSizeFitTestsFixedSizeTableViewCell sizeThatFitsCount], (NSUInteger)0);
    XCTAssertEqual(configurationCount, (NSUInteger)0);
}

- (void)testTableViewRemeasuresAfterInvalidatingKey {
    UITableView *tableView = [self newTableView];
    NSUInteger configurationCount = 0;
    [self measureTableView:tableView key:@"k" configurationCount:&configurationCount];
    NSUInteger sizeThatFitsCountAfterFirst = [JSLayoutSizeFitTestsFixedSizeTableViewCell sizeThatFitsCount];

    [tableView js_invalidateFittingHeightForCacheKey:@"k"];
    XCTAssertFalse(([tableView js_containsCacheKey:@"k"]));

    CGFloat remeasured = [self measureTableView:tableView key:@"k" configurationCount:&configurationCount];
    XCTAssertEqualWithAccuracy(remeasured, 60.0, 0.001);
    XCTAssertGreaterThan([JSLayoutSizeFitTestsFixedSizeTableViewCell sizeThatFitsCount], sizeThatFitsCountAfterFirst);
    XCTAssertEqual(configurationCount, (NSUInteger)2);
}

#pragma mark - 缓存 key

- (void)testIndexPathSizeFitCacheKey {
    XCTAssertEqualObjects([NSIndexPath indexPathForRow:2 inSection:1].js_sizeFitCacheKey, @"section:1|row:2");
    XCTAssertEqualObjects([NSIndexPath indexPathForItem:3 inSection:0].js_sizeFitCacheKey, @"section:0|row:3");
}

@end
