//
//  JSLayoutSizeFitCacheBuilder.h
//  JSLayoutSizeFit
//
//  Created by jiasong on 2022/10/17.
//

#import <Foundation/Foundation.h>
#import "JSLayoutSizeFitCache.h"

NS_ASSUME_NONNULL_BEGIN

@interface JSLayoutSizeFitCacheBuilder : NSObject <JSLayoutSizeFitCache>

/// 本实例每个分桶的条目上限，0 表示不限，默认 3000。修改后会同步到已存在的分桶。
/// 分桶内部按「代」淘汰：当代写满后转为只读的上一代、下次换代时才丢弃，所以条目总数通常不超过该值的两倍，详见 JSLayoutSizeFitCacheDictionary.h。
@property (nonatomic, assign) NSUInteger countLimit;

/// 当前缓存的条目总数（所有分桶合计；同一 key 在两代并存时会重复计）
@property (nonatomic, readonly) NSUInteger cachedValueCount;

@end

NS_ASSUME_NONNULL_END
