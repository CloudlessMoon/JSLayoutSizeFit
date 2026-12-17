//
//  JSLayoutSizeFitCacheDictionary.m
//  JSLayoutSizeFit
//
//  Created by jiasong on 2020/9/3.
//  Copyright © 2020 RuanMei. All rights reserved.
//

#import "JSLayoutSizeFitCacheDictionary.h"

@interface JSLayoutSizeFitCacheDictionary ()

@property (nonatomic, strong) NSMutableDictionary *cacheDictionary;
/// 只读的上一代，换代时由当代整体转来，下一次换代时整体丢弃
@property (nonatomic, strong) NSMutableDictionary *previousCacheDictionary;

@end

@implementation JSLayoutSizeFitCacheDictionary

- (instancetype)init {
    if (self = [super init]) {
        _cacheDictionary = [NSMutableDictionary dictionary];
        _previousCacheDictionary = [NSMutableDictionary dictionary];
    }
    return self;
}

- (NSUInteger)count {
    return self.cacheDictionary.count + self.previousCacheDictionary.count;
}

- (BOOL)containsKey:(id<NSCopying>)key {
    return [self objectForKey:key] != nil;
}

- (void)setObject:(id)object forKey:(id<NSCopying>)key {
    if (key != nil && object != nil) {
        /// 当代写满时换代：当代转为只读的上一代，旧上一代整体丢弃
        if (self.countLimit > 0 && self.cacheDictionary.count >= self.countLimit) {
            self.previousCacheDictionary = self.cacheDictionary;
            self.cacheDictionary = [NSMutableDictionary dictionary];
        }
        [self.cacheDictionary setObject:object forKey:key];
    }
}

- (nullable id)objectForKey:(id<NSCopying>)key {
    if (key != nil) {
        id object = [self.cacheDictionary objectForKey:key];
        if (!object && self.previousCacheDictionary.count > 0) {
            object = [self.previousCacheDictionary objectForKey:key];
        }
        return object;
    }
    return nil;
}

- (void)removeObjectForKey:(id<NSCopying>)key {
    if (key != nil) {
        [self.cacheDictionary removeObjectForKey:key];
        [self.previousCacheDictionary removeObjectForKey:key];
    }
}

- (void)removeAllObjects {
    [self.cacheDictionary removeAllObjects];
    [self.previousCacheDictionary removeAllObjects];
}

- (void)addCachesFromCache:(JSLayoutSizeFitCacheDictionary *)otherCache {
    NSDictionary *previousDictionary = otherCache.previousCacheDictionary ? : @{};
    [self.cacheDictionary addEntriesFromDictionary:previousDictionary];
    NSDictionary *dictionary = otherCache.cacheDictionary ? : @{};
    [self.cacheDictionary addEntriesFromDictionary:dictionary];
}

#pragma mark - NSCopying

- (id)copyWithZone:(NSZone *)zone {
    JSLayoutSizeFitCacheDictionary *newCache = [[JSLayoutSizeFitCacheDictionary allocWithZone:zone] init];
    newCache.countLimit = self.countLimit;
    [newCache addCachesFromCache:self];
    return newCache;
}

@end
