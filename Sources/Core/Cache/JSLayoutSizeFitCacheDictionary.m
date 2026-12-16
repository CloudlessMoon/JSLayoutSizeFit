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

@end

@implementation JSLayoutSizeFitCacheDictionary

- (instancetype)init {
    if (self = [super init]) {
        _cacheDictionary = [NSMutableDictionary dictionary];
    }
    return self;
}

- (BOOL)containsKey:(id<NSCopying>)key {
    return [self objectForKey:key] != nil;
}

- (void)setObject:(id)object forKey:(id<NSCopying>)key {
    if (key != nil && object != nil) {
        [self.cacheDictionary setObject:object forKey:key];
    }
}

- (nullable id)objectForKey:(id<NSCopying>)key {
    if (key != nil) {
        return [self.cacheDictionary objectForKey:key];
    }
    return nil;
}

- (void)removeObjectForKey:(id<NSCopying>)key {
    if (key != nil) {
        [self.cacheDictionary removeObjectForKey:key];
    }
}

- (void)removeAllObjects {
    [self.cacheDictionary removeAllObjects];
}

- (void)addCachesFromCache:(JSLayoutSizeFitCacheDictionary *)otherCache {
    NSDictionary *dictionary = otherCache.cacheDictionary ? : @{};
    [self.cacheDictionary addEntriesFromDictionary:dictionary];
}

#pragma mark - NSCopying

- (id)copyWithZone:(NSZone *)zone {
    JSLayoutSizeFitCacheDictionary *newCache = [[JSLayoutSizeFitCacheDictionary allocWithZone:zone] init];
    [newCache addCachesFromCache:self];
    return newCache;
}

@end
