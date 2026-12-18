//
//  JSLayoutSizeFitCacheBuilderTests.m
//  JSLayoutSizeFitExampleTests
//
//  Created by jiasong on 2026/12/16.
//

#import <UIKit/UIKit.h>
#import <XCTest/XCTest.h>
#import <JSLayoutSizeFit/JSLayoutSizeFit.h>

@interface JSLayoutSizeFitCacheBuilderTests : XCTestCase

@end

@implementation JSLayoutSizeFitCacheBuilderTests

#pragma mark - Helpers

- (UIView *)viewWithWidth:(CGFloat)width {
    return [[UIView alloc] initWithFrame:CGRectMake(0, 0, width, 800)];
}

#pragma mark - 默认上限

- (void)testCountLimitDefaultsTo3000 {
    JSLayoutSizeFitCacheBuilder *builder = [[JSLayoutSizeFitCacheBuilder alloc] init];
    XCTAssertEqual(builder.countLimit, 3000u);
}

#pragma mark - 分桶

- (void)testValuesAreIsolatedPerWidthBucket {
    JSLayoutSizeFitCacheBuilder *builder = [[JSLayoutSizeFitCacheBuilder alloc] init];
    UIView *viewA = [self viewWithWidth:390];
    UIView *viewB = [self viewWithWidth:320];
    [builder setValue:@"a" forCacheKey:@"k" inView:viewA];
    [builder setValue:@"b" forCacheKey:@"k" inView:viewB];
    XCTAssertEqualObjects([builder valueForCacheKey:@"k" inView:viewA], @"a");
    XCTAssertEqualObjects([builder valueForCacheKey:@"k" inView:viewB], @"b");
    XCTAssertEqual(builder.cachedValueCount, 2u);
}

- (void)testBucketKeyRoundedToThreeDecimals {
    JSLayoutSizeFitCacheBuilder *builder = [[JSLayoutSizeFitCacheBuilder alloc] init];
    UIView *v1 = [self viewWithWidth:390.0001];
    UIView *v2 = [self viewWithWidth:390.0002];
    UIView *v3 = [self viewWithWidth:390.0006];
    [builder setValue:@"1" forCacheKey:@"k" inView:v1];
    XCTAssertEqualObjects([builder valueForCacheKey:@"k" inView:v2], @"1");
    XCTAssertEqual(builder.cachedValueCount, 1u);
    [builder setValue:@"2" forCacheKey:@"k" inView:v2];
    XCTAssertEqualObjects([builder valueForCacheKey:@"k" inView:v1], @"2");
    XCTAssertEqual(builder.cachedValueCount, 1u);
    [builder setValue:@"3" forCacheKey:@"k" inView:v3];
    XCTAssertEqualObjects([builder valueForCacheKey:@"k" inView:v1], @"2");
    XCTAssertEqual(builder.cachedValueCount, 2u);
}

- (void)testWidthChangeSwitchesBucketAndKeepsOldBucket {
    JSLayoutSizeFitCacheBuilder *builder = [[JSLayoutSizeFitCacheBuilder alloc] init];
    UIView *view = [self viewWithWidth:390];
    [builder setValue:@"v1" forCacheKey:@"k" inView:view];
    view.bounds = CGRectMake(0, 0, 500, 800);
    XCTAssertNil([builder valueForCacheKey:@"k" inView:view]);
    [builder setValue:@"v2" forCacheKey:@"k" inView:view];
    view.bounds = CGRectMake(0, 0, 390, 800);
    XCTAssertEqualObjects([builder valueForCacheKey:@"k" inView:view], @"v1");
    XCTAssertEqual(builder.cachedValueCount, 2u);
}

- (void)testScrollViewBucketRules {
    /// (1) UITableView 按容器宽分桶，与高度无关
    {
        JSLayoutSizeFitCacheBuilder *builder = [[JSLayoutSizeFitCacheBuilder alloc] init];
        UITableView *tableA = [[UITableView alloc] initWithFrame:CGRectMake(0, 0, 390, 800) style:UITableViewStylePlain];
        UITableView *tableB = [[UITableView alloc] initWithFrame:CGRectMake(0, 0, 390, 1200) style:UITableViewStylePlain];
        [builder setValue:@"a" forCacheKey:@"k" inView:tableA];
        XCTAssertEqualObjects([builder valueForCacheKey:@"k" inView:tableB], @"a");
    }
    /// (2) 普通 UIScrollView 按整个 size 分桶
    {
        JSLayoutSizeFitCacheBuilder *builder = [[JSLayoutSizeFitCacheBuilder alloc] init];
        UIScrollView *scrollA = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, 390, 800)];
        UIScrollView *scrollB = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, 390, 1200)];
        [builder setValue:@"s" forCacheKey:@"k" inView:scrollA];
        XCTAssertNil([builder valueForCacheKey:@"k" inView:scrollB]);
        [builder setValue:@"s2" forCacheKey:@"k" inView:scrollB];
        XCTAssertEqualObjects([builder valueForCacheKey:@"k" inView:scrollA], @"s");
    }
    /// (3) 纵向 UICollectionViewFlowLayout 按宽分桶，与高度无关
    {
        JSLayoutSizeFitCacheBuilder *builder = [[JSLayoutSizeFitCacheBuilder alloc] init];
        UICollectionViewFlowLayout *layoutA = [[UICollectionViewFlowLayout alloc] init];
        UICollectionViewFlowLayout *layoutB = [[UICollectionViewFlowLayout alloc] init];
        UICollectionView *cvA = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 0, 390, 800) collectionViewLayout:layoutA];
        UICollectionView *cvB = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 0, 390, 1200) collectionViewLayout:layoutB];
        [builder setValue:@"c" forCacheKey:@"k" inView:cvA];
        XCTAssertEqualObjects([builder valueForCacheKey:@"k" inView:cvB], @"c");
    }
    /// (4) 横向 flow layout 按高分桶，与纵向互相隔离
    {
        JSLayoutSizeFitCacheBuilder *builder = [[JSLayoutSizeFitCacheBuilder alloc] init];
        UICollectionViewFlowLayout *verticalLayout = [[UICollectionViewFlowLayout alloc] init];
        UICollectionViewFlowLayout *horizontalLayout = [[UICollectionViewFlowLayout alloc] init];
        horizontalLayout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
        UICollectionView *cvV = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 0, 390, 800) collectionViewLayout:verticalLayout];
        UICollectionView *cvH = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 0, 390, 800) collectionViewLayout:horizontalLayout];
        [builder setValue:@"v" forCacheKey:@"k" inView:cvV];
        XCTAssertNil([builder valueForCacheKey:@"k" inView:cvH]);
        [builder setValue:@"h" forCacheKey:@"k" inView:cvH];
        XCTAssertEqualObjects([builder valueForCacheKey:@"k" inView:cvV], @"v");
        XCTAssertEqual(builder.cachedValueCount, 2u);
    }
}

#pragma mark - 失效

- (void)testInvalidateValueForCacheKeyRemovesKeyFromAllBuckets {
    JSLayoutSizeFitCacheBuilder *builder = [[JSLayoutSizeFitCacheBuilder alloc] init];
    UIView *viewA = [self viewWithWidth:390];
    UIView *viewB = [self viewWithWidth:320];
    UIView *viewC = [self viewWithWidth:430];
    for (UIView *view in @[viewA, viewB, viewC]) {
        [builder setValue:@"vk" forCacheKey:@"k" inView:view];
        [builder setValue:@"vother" forCacheKey:@"other" inView:view];
    }
    XCTAssertEqual(builder.cachedValueCount, 6u);
    [builder invalidateValueForCacheKey:@"k" inView:viewA];
    XCTAssertNil([builder valueForCacheKey:@"k" inView:viewA]);
    XCTAssertNil([builder valueForCacheKey:@"k" inView:viewB]);
    XCTAssertNil([builder valueForCacheKey:@"k" inView:viewC]);
    XCTAssertEqualObjects([builder valueForCacheKey:@"other" inView:viewA], @"vother");
    XCTAssertEqualObjects([builder valueForCacheKey:@"other" inView:viewB], @"vother");
    XCTAssertEqualObjects([builder valueForCacheKey:@"other" inView:viewC], @"vother");
    XCTAssertEqual(builder.cachedValueCount, 3u);
}

- (void)testInvalidateAllValueInViewClearsEveryBucket {
    JSLayoutSizeFitCacheBuilder *builder = [[JSLayoutSizeFitCacheBuilder alloc] init];
    UIView *viewA = [self viewWithWidth:390];
    UIView *viewB = [self viewWithWidth:320];
    [builder setValue:@"va1" forCacheKey:@"a1" inView:viewA];
    [builder setValue:@"va2" forCacheKey:@"a2" inView:viewA];
    [builder setValue:@"vb1" forCacheKey:@"b1" inView:viewB];
    [builder setValue:@"vb2" forCacheKey:@"b2" inView:viewB];
    XCTAssertEqual(builder.cachedValueCount, 4u);
    [builder invalidateAllValueInView:viewA];
    XCTAssertEqual(builder.cachedValueCount, 0u);
    XCTAssertNil([builder valueForCacheKey:@"a1" inView:viewA]);
    XCTAssertNil([builder valueForCacheKey:@"a2" inView:viewA]);
    XCTAssertNil([builder valueForCacheKey:@"b1" inView:viewB]);
    XCTAssertNil([builder valueForCacheKey:@"b2" inView:viewB]);
    [builder setValue:@"vnew" forCacheKey:@"a1" inView:viewA];
    XCTAssertEqualObjects([builder valueForCacheKey:@"a1" inView:viewA], @"vnew");
}

#pragma mark - 条目上限

- (void)testCountLimitAppliesToExistingAndNewBuckets {
    JSLayoutSizeFitCacheBuilder *builder = [[JSLayoutSizeFitCacheBuilder alloc] init];
    UIView *viewA = [self viewWithWidth:390];
    [builder setValue:@"vk1" forCacheKey:@"k1" inView:viewA];
    builder.countLimit = 3;
    [builder setValue:@"vk2" forCacheKey:@"k2" inView:viewA];
    [builder setValue:@"vk3" forCacheKey:@"k3" inView:viewA];
    [builder setValue:@"vk4" forCacheKey:@"k4" inView:viewA];
    XCTAssertEqual(builder.cachedValueCount, 4u);
    XCTAssertEqualObjects([builder valueForCacheKey:@"k1" inView:viewA], @"vk1");
    [builder setValue:@"vk5" forCacheKey:@"k5" inView:viewA];
    [builder setValue:@"vk6" forCacheKey:@"k6" inView:viewA];
    XCTAssertEqual(builder.cachedValueCount, 6u);
    [builder setValue:@"vk7" forCacheKey:@"k7" inView:viewA];
    XCTAssertEqual(builder.cachedValueCount, 4u);
    XCTAssertNil([builder valueForCacheKey:@"k1" inView:viewA]);
    XCTAssertNil([builder valueForCacheKey:@"k2" inView:viewA]);
    XCTAssertNil([builder valueForCacheKey:@"k3" inView:viewA]);
    XCTAssertEqualObjects([builder valueForCacheKey:@"k4" inView:viewA], @"vk4");
    XCTAssertEqualObjects([builder valueForCacheKey:@"k5" inView:viewA], @"vk5");
    XCTAssertEqualObjects([builder valueForCacheKey:@"k6" inView:viewA], @"vk6");
    XCTAssertEqualObjects([builder valueForCacheKey:@"k7" inView:viewA], @"vk7");
    UIView *viewB = [self viewWithWidth:320];
    [builder setValue:@"vj1" forCacheKey:@"j1" inView:viewB];
    [builder setValue:@"vj2" forCacheKey:@"j2" inView:viewB];
    [builder setValue:@"vj3" forCacheKey:@"j3" inView:viewB];
    [builder setValue:@"vj4" forCacheKey:@"j4" inView:viewB];
    XCTAssertEqual(builder.cachedValueCount, 8u);
    XCTAssertEqualObjects([builder valueForCacheKey:@"j1" inView:viewB], @"vj1");
}

#pragma mark - nil 参数

- (void)testNilCacheKeyIsNotStored {
    JSLayoutSizeFitCacheBuilder *builder = [[JSLayoutSizeFitCacheBuilder alloc] init];
    UIView *view = [self viewWithWidth:390];
    id<NSCopying> nilKey = nil;
    [builder setValue:@"v" forCacheKey:nilKey inView:view];
    XCTAssertEqual(builder.cachedValueCount, 0u);
    XCTAssertNil([builder valueForCacheKey:nilKey inView:view]);
    XCTAssertFalse([builder containsCacheKey:nilKey inView:view]);
    [builder invalidateValueForCacheKey:nilKey inView:view];
    XCTAssertEqual(builder.cachedValueCount, 0u);
}

#pragma mark - contains

- (void)testContainsCacheKey {
    JSLayoutSizeFitCacheBuilder *builder = [[JSLayoutSizeFitCacheBuilder alloc] init];
    UIView *view = [self viewWithWidth:390];
    XCTAssertFalse([builder containsCacheKey:@"k" inView:view]);
    [builder setValue:@"v" forCacheKey:@"k" inView:view];
    XCTAssertTrue([builder containsCacheKey:@"k" inView:view]);
    [builder invalidateValueForCacheKey:@"k" inView:view];
    XCTAssertFalse([builder containsCacheKey:@"k" inView:view]);
}

@end
