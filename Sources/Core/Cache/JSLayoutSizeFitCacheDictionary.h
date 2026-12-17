//
//  JSLayoutSizeFitCacheDictionary.h
//  JSLayoutSizeFit
//
//  Created by jiasong on 2020/9/3.
//  Copyright © 2020 RuanMei. All rights reserved.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// 非线程安全，仅可在主线程使用
/// 本库内部使用的带 key 缓存容器，业务方一般无需直接使用
@interface JSLayoutSizeFitCacheDictionary : NSObject <NSCopying>

/// 单代条目上限，0 表示不限，默认 0。
/// 当代写满后再写入会「换代」：当代整体转为只读的上一代（仍可读），新条目写入新的当代；
/// 下一次换代时旧的上一代被整体丢弃。因此条目总数通常不超过上限的两倍
/// （复制或合并出来的实例例外：它们的当代一开始就可能超过上限，下一次写入即换代）。
@property (nonatomic, assign) NSUInteger countLimit;

/// 条目总数（当代 + 上一代）
@property (nonatomic, readonly) NSUInteger count;

- (BOOL)containsKey:(id<NSCopying>)key;

- (nullable id)objectForKey:(id<NSCopying>)key;

- (void)setObject:(id)object forKey:(id<NSCopying>)key;

- (void)removeObjectForKey:(id<NSCopying>)key;
- (void)removeAllObjects;

- (void)addCachesFromCache:(JSLayoutSizeFitCacheDictionary *)otherCache;

@end

NS_ASSUME_NONNULL_END
