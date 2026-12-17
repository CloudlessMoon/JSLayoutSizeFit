//
//  JSLayoutSizeFitCache.h
//  JSLayoutSizeFit
//
//  Created by jiasong on 2022/10/17.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// 列表视图布局尺寸缓存协议
/// - 仅可在主线程调用，实现类不保证线程安全；
/// - 默认实现为 JSLayoutSizeFitCacheBuilder，与单个列表视图绑定，cacheKey 只需在同一个 cache 实例内唯一；
/// - 读取端直接按类型取值、不做类型校验，读取到的类型必须与写入时一致：
///   UICollectionView 的尺寸缓存值是 NSValue（CGSize），UITableView 的高度缓存值是 NSNumber（CGFloat）；
///   不要把同一个 cache 实例同时用作某个 tableView 的高度缓存和某个 collectionView 的尺寸缓存，
///   两者值类型不同，读到对方写入的值会崩溃或得到错误结果。
@protocol JSLayoutSizeFitCache <NSObject>

@required
- (BOOL)containsCacheKey:(id<NSCopying>)cacheKey inView:(__kindof UIView *)view;

/// 返回 nil 表示未缓存；已缓存但数值为零的对象不是 nil
- (nullable id)valueForCacheKey:(id<NSCopying>)cacheKey inView:(__kindof UIView *)view;

- (void)setValue:(id)value forCacheKey:(id<NSCopying>)cacheKey inView:(__kindof UIView *)view;

- (void)invalidateValueForCacheKey:(id<NSCopying>)cacheKey inView:(__kindof UIView *)view;
- (void)invalidateAllValueInView:(__kindof UIView *)view;

@end

NS_ASSUME_NONNULL_END
