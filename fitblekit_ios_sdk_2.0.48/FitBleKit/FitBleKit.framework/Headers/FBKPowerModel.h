/*-****************************************************************************************
* Copyright: Shenzhen Onecoder Technology Co., Ltd
* File Name: FBKPowerModel
* Function : FBKPowerModel
* Editor   : Pendy
* Version  : 1.0.1
* Date     : 2025.03.20
******************************************************************************************/

#import <Foundation/Foundation.h>

@interface FBKPowerModel : NSObject

@property (assign, nonatomic) int power;  // 实时功率

@property (assign, nonatomic) double leftBalance; // 左踏板功率占比

@property (assign, nonatomic) double rightBalance; // 右踏板功率占比

@property (assign, nonatomic) int accumulatedTorque; // 累积扭矩

@property (assign, nonatomic) double whellDiameter; // 轮径周长

@property (assign, nonatomic) long wheelCount; // 累计轮转次数

@property (assign, nonatomic) double wheelTime; // 最后一次轮转时间

@property (assign, nonatomic) double realSpeed; // 当前速度

@property (assign, nonatomic) double realDistance; // 实时距离

@property (assign, nonatomic) int cadenceCount; // 累计曲柄转数

@property (assign, nonatomic) double cadenceTime; // 最后一次曲柄事件时间

@property (assign, nonatomic) int realCadence; // 当前踏频

@property (assign, nonatomic) int maxForce;  // 单次曲柄周期内最大力值(牛顿N)

@property (assign, nonatomic) int minForce;  // 单次曲柄周期内最小力值(牛顿N)

@property (assign, nonatomic) double maxTorque; // 最大扭矩值

@property (assign, nonatomic) double minTorque; // 最小扭矩值

@property (assign, nonatomic) int maxAngle; // 最大角度

@property (assign, nonatomic) int minAngle; // 最小角度

@property (assign, nonatomic) int topDeadSpotAngle; // 上死点角度

@property (assign, nonatomic) int bottomDeadSpotAngle; // 下死点角度

@property (assign, nonatomic) double accumulatedEnergy; // 累计能量

@property (strong, nonatomic) NSString *createTime;

@end
