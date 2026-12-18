//
//  JSLayoutSizeFitCacheDictionaryTests.m
//  JSLayoutSizeFitExampleTests
//
//  Created by jiasong on 2026/12/16.
//

#import <XCTest/XCTest.h>
#import <JSLayoutSizeFit/JSLayoutSizeFit.h>

@interface JSLayoutSizeFitCacheDictionaryTests : XCTestCase

@end

@implementation JSLayoutSizeFitCacheDictionaryTests {
    JSLayoutSizeFitCacheDictionary *_cache;
}

- (void)setUp {
    [super setUp];
    _cache = [[JSLayoutSizeFitCacheDictionary alloc] init];
}

#pragma mark - 上限与默认值

- (void)testCountLimitDefaultsToUnlimited {
    XCTAssertEqual(_cache.countLimit, 0u);
    for (NSUInteger i = 0; i < 3000; i++) {
        NSString *key = [NSString stringWithFormat:@"k%lu", (unsigned long)i];
        [_cache setObject:[NSString stringWithFormat:@"v%@", key] forKey:key];
    }
    XCTAssertEqual(_cache.count, 3000u);
    XCTAssertEqualObjects([_cache objectForKey:@"k0"], @"vk0");
    XCTAssertEqualObjects([_cache objectForKey:@"k2999"], @"vk2999");
}

#pragma mark - nil 参数

- (void)testNilKeyOrObjectIgnored {
    id nilObject = nil;
    id<NSCopying> nilKey = nil;
    [_cache setObject:nilObject forKey:@"k"];
    XCTAssertEqual(_cache.count, 0u);
    [_cache setObject:@"v" forKey:nilKey];
    XCTAssertEqual(_cache.count, 0u);
    XCTAssertNil([_cache objectForKey:nilKey]);
    XCTAssertFalse([_cache containsKey:nilKey]);
    [_cache setObject:nilObject forKey:nilKey];
    [_cache removeObjectForKey:nilKey];
    XCTAssertEqual(_cache.count, 0u);
}

#pragma mark - 删除

- (void)testRemoveObjectForKey {
    [_cache setObject:@"va" forKey:@"a"];
    [_cache setObject:@"vb" forKey:@"b"];
    [_cache removeObjectForKey:@"a"];
    XCTAssertEqual(_cache.count, 1u);
    XCTAssertNil([_cache objectForKey:@"a"]);
    XCTAssertEqualObjects([_cache objectForKey:@"b"], @"vb");
    [_cache removeObjectForKey:@"not-exist"];
    XCTAssertEqual(_cache.count, 1u);
}

- (void)testRemoveAllObjects {
    [_cache setObject:@"va" forKey:@"a"];
    [_cache setObject:@"vb" forKey:@"b"];
    [_cache removeAllObjects];
    XCTAssertEqual(_cache.count, 0u);
    XCTAssertNil([_cache objectForKey:@"a"]);
    XCTAssertNil([_cache objectForKey:@"b"]);
}

#pragma mark - 换代

- (void)testGenerationKeepsPreviousReadable {
    _cache.countLimit = 3;
    [_cache setObject:@"va" forKey:@"a"];
    [_cache setObject:@"vb" forKey:@"b"];
    [_cache setObject:@"vc" forKey:@"c"];
    XCTAssertEqual(_cache.count, 3u);
    [_cache setObject:@"vd" forKey:@"d"];
    XCTAssertEqual(_cache.count, 4u);
    XCTAssertEqualObjects([_cache objectForKey:@"a"], @"va");
    XCTAssertEqualObjects([_cache objectForKey:@"b"], @"vb");
    XCTAssertEqualObjects([_cache objectForKey:@"c"], @"vc");
    XCTAssertEqualObjects([_cache objectForKey:@"d"], @"vd");
    [_cache setObject:@"ve" forKey:@"e"];
    [_cache setObject:@"vf" forKey:@"f"];
    XCTAssertEqual(_cache.count, 6u);
    XCTAssertEqualObjects([_cache objectForKey:@"a"], @"va");
    XCTAssertEqualObjects([_cache objectForKey:@"b"], @"vb");
    XCTAssertEqualObjects([_cache objectForKey:@"c"], @"vc");
    XCTAssertEqualObjects([_cache objectForKey:@"d"], @"vd");
    XCTAssertEqualObjects([_cache objectForKey:@"e"], @"ve");
    XCTAssertEqualObjects([_cache objectForKey:@"f"], @"vf");
    [_cache setObject:@"vg" forKey:@"g"];
    XCTAssertEqual(_cache.count, 4u);
    XCTAssertNil([_cache objectForKey:@"a"]);
    XCTAssertNil([_cache objectForKey:@"b"]);
    XCTAssertNil([_cache objectForKey:@"c"]);
    XCTAssertEqualObjects([_cache objectForKey:@"d"], @"vd");
    XCTAssertEqualObjects([_cache objectForKey:@"e"], @"ve");
    XCTAssertEqualObjects([_cache objectForKey:@"f"], @"vf");
    XCTAssertEqualObjects([_cache objectForKey:@"g"], @"vg");
}

- (void)testRemoveObjectKeyAffectsBothGenerations {
    _cache.countLimit = 2;
    [_cache setObject:@"va" forKey:@"a"];
    [_cache setObject:@"vb" forKey:@"b"];
    [_cache setObject:@"vc" forKey:@"c"];
    XCTAssertEqual(_cache.count, 3u);
    [_cache removeObjectForKey:@"a"];
    XCTAssertEqual(_cache.count, 2u);
    XCTAssertNil([_cache objectForKey:@"a"]);
    XCTAssertEqualObjects([_cache objectForKey:@"b"], @"vb");
    XCTAssertEqualObjects([_cache objectForKey:@"c"], @"vc");
    [_cache removeObjectForKey:@"c"];
    XCTAssertEqual(_cache.count, 1u);
    XCTAssertNil([_cache objectForKey:@"c"]);
    XCTAssertEqualObjects([_cache objectForKey:@"b"], @"vb");
    [_cache removeObjectForKey:@"b"];
    XCTAssertEqual(_cache.count, 0u);
}

- (void)testOverwriteKeyLivesInCurrentGeneration {
    _cache.countLimit = 2;
    [_cache setObject:@"va" forKey:@"a"];
    [_cache setObject:@"vb" forKey:@"b"];
    [_cache setObject:@"vc" forKey:@"c"];
    [_cache setObject:@"va2" forKey:@"a"];
    XCTAssertEqualObjects([_cache objectForKey:@"a"], @"va2");
    XCTAssertEqual(_cache.count, 4u);
    [_cache setObject:@"vd" forKey:@"d"];
    XCTAssertEqual(_cache.count, 3u);
    XCTAssertEqualObjects([_cache objectForKey:@"a"], @"va2");
    XCTAssertNil([_cache objectForKey:@"b"]);
    XCTAssertEqualObjects([_cache objectForKey:@"c"], @"vc");
    XCTAssertEqualObjects([_cache objectForKey:@"d"], @"vd");
}

- (void)testLoweringCountLimitTakesEffectOnNextWrite {
    for (NSUInteger i = 1; i <= 10; i++) {
        NSString *key = [NSString stringWithFormat:@"a%lu", (unsigned long)i];
        [_cache setObject:[NSString stringWithFormat:@"v%@", key] forKey:key];
    }
    XCTAssertEqual(_cache.count, 10u);
    _cache.countLimit = 3;
    [_cache setObject:@"vx" forKey:@"x"];
    XCTAssertEqual(_cache.count, 11u);
    for (NSUInteger i = 1; i <= 10; i++) {
        NSString *key = [NSString stringWithFormat:@"a%lu", (unsigned long)i];
        XCTAssertEqualObjects([_cache objectForKey:key], ([NSString stringWithFormat:@"v%@", key]));
    }
    XCTAssertEqualObjects([_cache objectForKey:@"x"], @"vx");
    [_cache setObject:@"vy" forKey:@"y"];
    XCTAssertEqual(_cache.count, 12u);
    [_cache setObject:@"vz" forKey:@"z"];
    XCTAssertEqual(_cache.count, 13u);
    [_cache setObject:@"vw" forKey:@"w"];
    XCTAssertEqual(_cache.count, 4u);
    for (NSUInteger i = 1; i <= 10; i++) {
        NSString *key = [NSString stringWithFormat:@"a%lu", (unsigned long)i];
        XCTAssertNil([_cache objectForKey:key]);
    }
    XCTAssertEqualObjects([_cache objectForKey:@"x"], @"vx");
    XCTAssertEqualObjects([_cache objectForKey:@"y"], @"vy");
    XCTAssertEqualObjects([_cache objectForKey:@"z"], @"vz");
    XCTAssertEqualObjects([_cache objectForKey:@"w"], @"vw");
}

- (void)testRaisingCountLimitStopsSwaps {
    _cache.countLimit = 2;
    [_cache setObject:@"va" forKey:@"a"];
    [_cache setObject:@"vb" forKey:@"b"];
    [_cache setObject:@"vc" forKey:@"c"];
    XCTAssertEqual(_cache.count, 3u);
    _cache.countLimit = 5;
    [_cache setObject:@"vd" forKey:@"d"];
    [_cache setObject:@"ve" forKey:@"e"];
    XCTAssertEqual(_cache.count, 5u);
    XCTAssertEqualObjects([_cache objectForKey:@"a"], @"va");
    XCTAssertEqualObjects([_cache objectForKey:@"b"], @"vb");
    XCTAssertEqualObjects([_cache objectForKey:@"c"], @"vc");
    XCTAssertEqualObjects([_cache objectForKey:@"d"], @"vd");
    XCTAssertEqualObjects([_cache objectForKey:@"e"], @"ve");
}

#pragma mark - 复制与合并

- (void)testCopyIsIndependentAndKeepsCountLimit {
    _cache.countLimit = 3;
    [_cache setObject:@"va" forKey:@"a"];
    [_cache setObject:@"vb" forKey:@"b"];
    [_cache setObject:@"vc" forKey:@"c"];
    [_cache setObject:@"vd" forKey:@"d"];
    XCTAssertEqual(_cache.count, 4u);
    JSLayoutSizeFitCacheDictionary *copy = (JSLayoutSizeFitCacheDictionary *)[_cache copy];
    XCTAssertEqual(copy.count, 4u);
    XCTAssertEqual(copy.countLimit, 3u);
    XCTAssertEqualObjects([copy objectForKey:@"a"], @"va");
    XCTAssertEqualObjects([copy objectForKey:@"b"], @"vb");
    XCTAssertEqualObjects([copy objectForKey:@"c"], @"vc");
    XCTAssertEqualObjects([copy objectForKey:@"d"], @"vd");
    [copy setObject:@"ve" forKey:@"e"];
    XCTAssertEqual(copy.count, 5u);
    XCTAssertEqualObjects([copy objectForKey:@"a"], @"va");
    XCTAssertEqualObjects([copy objectForKey:@"e"], @"ve");
    [copy removeObjectForKey:@"a"];
    XCTAssertEqual(copy.count, 4u);
    XCTAssertNil([copy objectForKey:@"a"]);
    XCTAssertEqual(_cache.count, 4u);
    XCTAssertEqualObjects([_cache objectForKey:@"a"], @"va");
}

- (void)testAddCachesFromCacheMergesBothGenerations {
    JSLayoutSizeFitCacheDictionary *source = [[JSLayoutSizeFitCacheDictionary alloc] init];
    source.countLimit = 2;
    [source setObject:@"va" forKey:@"a"];
    [source setObject:@"vb" forKey:@"b"];
    [source setObject:@"vb2" forKey:@"b"];
    XCTAssertEqual(source.count, 3u);
    JSLayoutSizeFitCacheDictionary *target = [[JSLayoutSizeFitCacheDictionary alloc] init];
    [target addCachesFromCache:source];
    XCTAssertEqual(target.count, 2u);
    XCTAssertEqualObjects([target objectForKey:@"a"], @"va");
    XCTAssertEqualObjects([target objectForKey:@"b"], @"vb2");
    JSLayoutSizeFitCacheDictionary *nilCache = nil;
    [target addCachesFromCache:nilCache];
    XCTAssertEqual(target.count, 2u);
}

@end
