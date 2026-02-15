/********************************************************************************
 * 文件名称：FBKApiPower.h
 * 内容摘要：Power API
 * 版本编号：1.0.1
 * 创建日期：2021年01月05日
 ********************************************************************************/

#import "FBKApiBsaeMethod.h"

@protocol FBKApiPowerDelegate <NSObject>
- (void)realTimePower:(int)power withCadence:(int)cadence andDevice:(id)bleDevice;
- (void)currentPower:(FBKPowerModel *)powerModel andDevice:(id)bleDevice;
- (void)calibrationPowerResult:(BOOL)status andValue:(int)value andDevice:(id)bleDevice;
- (void)setCrankLengthResult:(BOOL)status andDevice:(id)bleDevice;
- (void)getCrankLength:(BOOL)status andValue:(double)value andDevice:(id)bleDevice;
@end


@interface FBKApiPower : FBKApiBsaeMethod

@property(assign,nonatomic)id <FBKApiPowerDelegate> delegate;

@property(assign,nonatomic) double whellDiameter;;

- (void)isDataEncryption:(BOOL)isEncryption;

- (void)calibrationPower;

- (void)setCrankLength:(double)crankLength;

- (void)getCrankLength;

@end
