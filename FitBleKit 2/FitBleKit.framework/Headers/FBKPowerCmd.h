/********************************************************************************
 * 文件名称：FBKPowerCmd.h
 * 内容摘要：功率计蓝牙命令
 * 版本编号：1.0.1
 * 创建日期：2021年01月04日
 ********************************************************************************/

#import <Foundation/Foundation.h>

typedef enum{
    PowerCalibration = 0,
    PowerEncryption = 1,
    GetCalibrationData = 2,
    SetCrankLength = 3,
    GetCrankLength = 4,
    ClearPowerModel = 5,
} PowerCmdNumber;


@interface FBKPowerCmd : NSObject

- (NSData *)calibrationPower;

- (NSData *)getCalibrationResult;

- (NSData *)setCrankLength:(int)crankLength;

- (NSData *)getCrankLength;

@end
