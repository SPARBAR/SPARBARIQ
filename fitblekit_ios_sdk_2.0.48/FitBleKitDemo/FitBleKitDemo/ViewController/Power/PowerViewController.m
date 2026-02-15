/********************************************************************************
 * 文件名称：PowerViewController.h
 * 内容摘要：功率
 * 版本编号：1.0.1
 * 创建日期：2021年01月05日
 ********************************************************************************/

#import "PowerViewController.h"
#import "BindDeviceViewController.h"

@interface PowerViewController ()<UITableViewDataSource, UITableViewDelegate, DeviceIdDelegate, FBKApiBsaeDataSource, FBKApiPowerDelegate> {
    UITableView    *m_cmdTableView;     // 命令列表
    NSMutableArray *m_cmdArray;         // 命令列表数据
    UILabel        *m_alertLab;         // 连接状态
    UILabel        *m_cmdInfoLab;       // 实时数据展示
    UITextView     *m_content;          // 获取到的数据展示
    UITableView    *m_deviceTableView;  // 设备列表
    NSMutableArray *m_deviceList;       // 设备列表数据
    int            m_maxNumber;         // 选择的设备数（不超过7个）
    int            m_chooseNumber;      // 选择设备展示的数据
}

@end

@implementation PowerViewController

#pragma mark - **************************** 系统方法 *****************************
/********************************************************************************
 * 方法名称：viewDidLoad
 * 功能描述：初始化
 * 输入参数：
 * 返回数据：
 ********************************************************************************/
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    
    m_maxNumber = 0;
    m_chooseNumber = 0;
    m_deviceList = [[NSMutableArray alloc] init];
    for (int i = 0; i < 7; i++) {
        FBKApiPower *powerApi = [[FBKApiPower alloc] init];
        powerApi.delegate = self;
        powerApi.dataSource = self;
        
        DeviceClass *myBleDevice = [[DeviceClass alloc] init];
        myBleDevice.bleDevice = powerApi;
        myBleDevice.deviceId = @"";
        myBleDevice.isAvailable = NO;
        myBleDevice.connectStatus = DeviceBleClosed;
        [m_deviceList addObject:myBleDevice];
    }
    
    
    for (int i = 0; i < m_deviceList.count; i++) {
        DeviceClass *myBleDevice = [m_deviceList objectAtIndex:i];
        [myBleDevice.bleDevice isDataEncryption:false];
    }
    
    m_cmdArray = [[NSMutableArray alloc] initWithObjects:
                  @"Calibration Power",
                  @"Get Crank Length",
                  @"Set Crank Length",
                  @"Device battery",
                  @"Device firmware version",
                  @"Device hardware version",
                  @"Device software version",
                  @"Device System data",
                  @"Device Model String",
                  @"Device Serial Number",
                  @"Device Manufacturer Name",
                  @"P_Mac Address",
                  @"P_Total Version",
                  @"P_Enter OTA Mode",
                  nil];
    
    [self loadHeadView];
    [self loadContentView];
}


/********************************************************************************
 * 方法名称：didReceiveMemoryWarning
 * 功能描述：内存警告时，释放内存
 * 输入参数：
 * 返回数据：
 ********************************************************************************/
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}


#pragma mark - **************************** 加载界面 *****************************
/********************************************************************************
 * 方法名称：loadHeadView
 * 功能描述：获取头视图
 * 输入参数：
 * 返回数据：
 ********************************************************************************/
- (void)loadHeadView {
    UIView *headerBackView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.view.frame.size.width, 80)];
    headerBackView.backgroundColor = [UIColor clearColor];
    [self.view addSubview:headerBackView];
    
    UIView *powerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.view.frame.size.width, 30)];
    powerView.backgroundColor = [UIColor clearColor];
    [headerBackView addSubview:powerView];
    
    UILabel *titleLab = [[UILabel alloc] initWithFrame:CGRectMake(0, 30, self.view.frame.size.width, 50)];
    titleLab.backgroundColor = [UIColor whiteColor];
    titleLab.text = @"Power";
    titleLab.textColor = [UIColor blackColor];
    titleLab.textAlignment = NSTextAlignmentCenter;
    titleLab.font = [UIFont systemFontOfSize:20];
    [headerBackView addSubview:titleLab];
    
    UIButton *headLeftBtn = [[UIButton alloc] initWithFrame:CGRectMake(0, 30, 80, 50)];
    headLeftBtn.backgroundColor = [UIColor clearColor];
    [headLeftBtn addTarget:self action:@selector(backAction) forControlEvents:UIControlEventTouchUpInside];
    [headerBackView addSubview:headLeftBtn];
    
    UIImageView *headLeftImg = [[UIImageView alloc] initWithFrame:CGRectMake(12, 13, 24, 24)];
    headLeftImg.backgroundColor = [UIColor clearColor];
    headLeftImg.image = [UIImage imageNamed:@"img_app_back.png"];
    [headLeftBtn addSubview:headLeftImg];
    
    UIButton *headRightBtn = [[UIButton alloc] initWithFrame:CGRectMake(self.view.frame.size.width-80, 30, 80, 50)];
    headRightBtn.backgroundColor = [UIColor clearColor];
    [headRightBtn setTitle:@"Device" forState:UIControlStateNormal];
    [headRightBtn setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    headRightBtn.titleLabel.font = [UIFont systemFontOfSize:15];
    [headRightBtn addTarget:self action:@selector(chooseDevice) forControlEvents:UIControlEventTouchUpInside];
    [headerBackView addSubview:headRightBtn];
    
    UIView *lineView = [[UIView alloc] initWithFrame:CGRectMake(0, 79, self.view.frame.size.width, 1)];
    lineView.backgroundColor = [UIColor lightGrayColor];
    [headerBackView addSubview:lineView];
}


/********************************************************************************
 * 方法名称：loadContentView
 * 功能描述：获取内容视图
 * 输入参数：
 * 返回数据：
 ********************************************************************************/
- (void)loadContentView {
    m_alertLab = [[UILabel alloc] initWithFrame:CGRectMake(0, 60, self.view.frame.size.width, 20)];
    m_alertLab.backgroundColor = [UIColor clearColor];
    m_alertLab.text = @"No device";
    m_alertLab.textColor = [UIColor redColor];
    m_alertLab.textAlignment = NSTextAlignmentCenter;
    m_alertLab.font = [UIFont systemFontOfSize:12];
    [self.view addSubview:m_alertLab];
    
    m_cmdInfoLab = [[UILabel alloc] initWithFrame:CGRectMake(0, 80, self.view.frame.size.width, 60)];
    m_cmdInfoLab.backgroundColor = [UIColor blackColor];
    m_cmdInfoLab.text = @"";
    m_cmdInfoLab.textColor = [UIColor whiteColor];
    m_cmdInfoLab.textAlignment = NSTextAlignmentCenter;
    m_cmdInfoLab.font = [UIFont systemFontOfSize:18];
    m_cmdInfoLab.numberOfLines = 3;
    [self.view addSubview:m_cmdInfoLab];
    
    UIView *lineView1 = [[UIView alloc] initWithFrame:CGRectMake(0, 59, self.view.frame.size.width, 1)];
    lineView1.backgroundColor = [UIColor lightGrayColor];
    [m_cmdInfoLab addSubview:lineView1];
    
    float cmdTableHi = 310;
    m_content = [[UITextView alloc] initWithFrame:CGRectMake(0, 140, self.view.frame.size.width, self.view.frame.size.height-140-cmdTableHi)];
    m_content.backgroundColor = [UIColor blackColor];
    m_content.font = [UIFont systemFontOfSize:16];
    m_content.text = @"";
    m_content.textColor = [UIColor whiteColor];
    [m_content setEditable:NO];
    [self.view addSubview:m_content];
    
    m_cmdTableView = [[UITableView alloc]initWithFrame:CGRectMake(0, self.view.frame.size.height-cmdTableHi, self.view.frame.size.width, cmdTableHi)];
    m_cmdTableView.delegate = self;
    m_cmdTableView.dataSource = self;
    m_cmdTableView.backgroundColor = [UIColor clearColor];
    m_cmdTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    if (@available(iOS 15.0, *)) {
        m_cmdTableView.sectionHeaderTopPadding = 0;
    }
    [self.view addSubview:m_cmdTableView];
    
    m_deviceTableView = [[UITableView alloc]initWithFrame:CGRectMake(self.view.frame.size.width, 80, self.view.frame.size.width, self.view.frame.size.height-80)];
    m_deviceTableView.delegate = self;
    m_deviceTableView.dataSource = self;
    m_deviceTableView.backgroundColor = [UIColor whiteColor];
    m_deviceTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    if (@available(iOS 15.0, *)) {
        m_deviceTableView.sectionHeaderTopPadding = 0;
    }
    [self.view addSubview:m_deviceTableView];
}


#pragma mark - **************************** 触发方法 *****************************
/********************************************************************************
 * 方法名称：backAction
 * 功能描述：返回
 * 输入参数：
 * 返回数据：
 ********************************************************************************/
- (void)backAction {
    if (m_deviceTableView.frame.origin.x < 10) {
        [UIView animateWithDuration:0.3f animations:^{
            self->m_deviceTableView.frame = CGRectMake(self.view.frame.size.width, 80, self.view.frame.size.width, self.view.frame.size.height-80);
        }];
        return;
    }
    
    for (int i = 0; i < m_deviceList.count; i++) {
        DeviceClass *myBleDevice = [m_deviceList objectAtIndex:i];
        if (myBleDevice.deviceId.length != 0) {
            FBKApiPower *powerApi = myBleDevice.bleDevice;
            [powerApi disconnectBleApi];
        }
    }
    [self.navigationController popViewControllerAnimated:YES];
}


/********************************************************************************
 * 方法名称：chooseDevice
 * 功能描述：选择设备
 * 输入参数：
 * 返回数据：
 ********************************************************************************/
- (void)chooseDevice {
    DeviceClass *myBleDevice = [m_deviceList objectAtIndex:m_chooseNumber];
    if (myBleDevice.deviceId.length > 0) {
        [UIView animateWithDuration:0.3f animations:^{
            self->m_deviceTableView.frame = CGRectMake(0, 80, self.view.frame.size.width, self.view.frame.size.height-80);
        }];
    }
    else {
        BindDeviceViewController *bindView = [[BindDeviceViewController alloc] init];
        bindView.scanDeviceType = BleDeviceCadence;
        bindView.delegate = self;
        [self.navigationController pushViewController:bindView animated:YES];
    }
}


#pragma mark - **************************** 数据回调 *****************************
/********************************************************************************
 * 方法名称：getDeviceId
 * 功能描述：得到设备ID
 * 输入参数：
 * 返回数据：
 ********************************************************************************/
- (void)getDeviceId:(NSArray *)deviceIdArray {
    m_maxNumber = (int)deviceIdArray.count;
    for (int i = 0; i < m_maxNumber; i++) {
        DeviceClass *myBleDevice = [m_deviceList objectAtIndex:i];
        myBleDevice.deviceId = [[deviceIdArray objectAtIndex:i] objectForKey:@"deviceId"];
        myBleDevice.deviceName = [[deviceIdArray objectAtIndex:i] objectForKey:@"deviceName"];
        if (myBleDevice.isAvailable) {
            FBKApiPower *powerApi = myBleDevice.bleDevice;
            [powerApi startConnectBleApi:myBleDevice.deviceId andIdType:DeviceIdUUID];
            NSLog(@"myBleDevice.deviceId %@",myBleDevice.deviceId);
        }
    }
    [m_deviceTableView reloadData];
}


/********************************************************************************
 * 方法名称：bleConnectStatus
 * 功能描述：蓝牙连接状态
 * 输入参数：
 * 返回数据：
 ********************************************************************************/
- (void)bleConnectStatus:(DeviceBleStatus)status andDevice:(id)bleDevice {
    FBKApiPower *powerApi = (FBKApiPower *)bleDevice;
    for (int i = 0; i < m_deviceList.count; i++) {
        DeviceClass *myBleDevice = [m_deviceList objectAtIndex:i];
        FBKApiPower *listApi = myBleDevice.bleDevice;
        if (powerApi == listApi) {
            myBleDevice.connectStatus = status;
            if (status == DeviceBleClosed) {
                myBleDevice.isAvailable = NO;
            }
            else if (status == DeviceBleIsOpen) {
                myBleDevice.isAvailable = YES;
                if (myBleDevice.deviceId.length > 0) {
                    [listApi startConnectBleApi:myBleDevice.deviceId andIdType:DeviceIdUUID];
                }
            }
            break;
        }
    }
    
    DeviceClass *myBleDevice = [m_deviceList objectAtIndex:m_chooseNumber];
    FBKApiPower *chooseApi = (FBKApiPower *)myBleDevice.bleDevice;
    if (chooseApi == powerApi) {
        m_alertLab.text = [ShowTools showDeviceStatus:status];
        if (!powerApi.isConnected) {
            m_content.text = @"power: --";
        }
    }
}


/********************************************************************************
 * 方法名称：bleConnectError
 * 功能描述：蓝牙连接错误信息
 * 输入参数：
 * 返回数据：
 ********************************************************************************/
- (void)bleConnectError:(id)error andDevice:(id)bleDevice {
    FBKApiPower *powerApi = (FBKApiPower *)bleDevice;
    DeviceClass *myBleDevice = [m_deviceList objectAtIndex:m_chooseNumber];
    FBKApiPower *chooseApi = (FBKApiPower *)myBleDevice.bleDevice;
    if (chooseApi == powerApi) {
        m_cmdInfoLab.text = [NSString stringWithFormat:@"Error: %@",error];
    }
}


/********************************************************************************
 * 方法名称：bleConnectLog
 * 功能描述：蓝牙连接LOG
 * 输入参数：
 * 返回数据：
 ********************************************************************************/
- (void)bleConnectLog:(NSString *)logString andDevice:(id)bleDevice {
    NSLog(@"logString --- %@",logString);
}


/********************************************************************************
 * 方法名称：devicePower
 * 功能描述：电量
 * 输入参数：
 * 返回数据：
 ********************************************************************************/
- (void)devicePower:(NSString *)power andDevice:(id)bleDevice {
    FBKApiPower *powerApi = (FBKApiPower *)bleDevice;
    DeviceClass *myBleDevice = [m_deviceList objectAtIndex:m_chooseNumber];
    FBKApiPower *chooseApi = (FBKApiPower *)myBleDevice.bleDevice;
    if (chooseApi == powerApi) {
        NSString *bai = @"%";
        m_cmdInfoLab.text = [NSString stringWithFormat:@"Power: %@%@",power,bai];
    }
}


/********************************************************************************
 * 方法名称：deviceFirmware
 * 功能描述：固件版本号
 * 输入参数：
 * 返回数据：
 ********************************************************************************/
- (void)deviceFirmware:(NSString *)version andDevice:(id)bleDevice {
    FBKApiPower *powerApi = (FBKApiPower *)bleDevice;
    DeviceClass *myBleDevice = [m_deviceList objectAtIndex:m_chooseNumber];
    FBKApiPower *chooseApi = (FBKApiPower *)myBleDevice.bleDevice;
    if (chooseApi == powerApi) {
        m_cmdInfoLab.text = [NSString stringWithFormat:@"Firmware version: %@",version];
    }
}


/********************************************************************************
 * 方法名称：deviceHardware
 * 功能描述：硬件版本号
 * 输入参数：
 * 返回数据：
 ********************************************************************************/
- (void)deviceHardware:(NSString *)version andDevice:(id)bleDevice {
    FBKApiPower *powerApi = (FBKApiPower *)bleDevice;
    DeviceClass *myBleDevice = [m_deviceList objectAtIndex:m_chooseNumber];
    FBKApiPower *chooseApi = (FBKApiPower *)myBleDevice.bleDevice;
    if (chooseApi == powerApi) {
        m_cmdInfoLab.text = [NSString stringWithFormat:@"Hardware version: %@",version];
    }
}


/********************************************************************************
 * 方法名称：deviceSoftware
 * 功能描述：软件版本号
 * 输入参数：
 * 返回数据：
 ********************************************************************************/
- (void)deviceSoftware:(NSString *)version andDevice:(id)bleDevice {
    FBKApiPower *powerApi = (FBKApiPower *)bleDevice;
    DeviceClass *myBleDevice = [m_deviceList objectAtIndex:m_chooseNumber];
    FBKApiPower *chooseApi = (FBKApiPower *)myBleDevice.bleDevice;
    if (chooseApi == powerApi) {
        m_cmdInfoLab.text = [NSString stringWithFormat:@"Software version: %@",version];
    }
}


- (void)deviceSystemData:(NSData *)systemData andDevice:(id)bleDevice {
    FBKApiPower *powerApi = (FBKApiPower *)bleDevice;
    DeviceClass *myBleDevice = [m_deviceList objectAtIndex:m_chooseNumber];
    FBKApiPower *chooseApi = (FBKApiPower *)myBleDevice.bleDevice;
    if (chooseApi == powerApi) {
        m_cmdInfoLab.text = [NSString stringWithFormat:@"System Data: %@",systemData];
    }
}

- (void)deviceModelString:(NSString *)modelString andDevice:(id)bleDevice {
    FBKApiPower *powerApi = (FBKApiPower *)bleDevice;
    DeviceClass *myBleDevice = [m_deviceList objectAtIndex:m_chooseNumber];
    FBKApiPower *chooseApi = (FBKApiPower *)myBleDevice.bleDevice;
    if (chooseApi == powerApi) {
        m_cmdInfoLab.text = [NSString stringWithFormat:@"Model String: %@",modelString];
    }
}

- (void)deviceSerialNumber:(NSString *)serialNumber andDevice:(id)bleDevice {
    FBKApiPower *powerApi = (FBKApiPower *)bleDevice;
    DeviceClass *myBleDevice = [m_deviceList objectAtIndex:m_chooseNumber];
    FBKApiPower *chooseApi = (FBKApiPower *)myBleDevice.bleDevice;
    if (chooseApi == powerApi) {
        m_cmdInfoLab.text = [NSString stringWithFormat:@"Serial Number: %@",serialNumber];
    }
}

- (void)deviceManufacturerName:(NSString *)manufacturerName andDevice:(id)bleDevice {
    FBKApiPower *powerApi = (FBKApiPower *)bleDevice;
    DeviceClass *myBleDevice = [m_deviceList objectAtIndex:m_chooseNumber];
    FBKApiPower *chooseApi = (FBKApiPower *)myBleDevice.bleDevice;
    if (chooseApi == powerApi) {
        m_cmdInfoLab.text = [NSString stringWithFormat:@"Manufacturer Name: %@",manufacturerName];
    }
}


/********************************************************************************
 * 方法名称：privateVersion
 * 功能描述：获取私有版本号
 * 输入参数：
 * 返回数据：
 ********************************************************************************/
- (void)privateVersion:(NSDictionary *)versionMap andDevice:(id)bleDevice {
    FBKApiPower *powerApi = (FBKApiPower *)bleDevice;
    DeviceClass *myBleDevice = [m_deviceList objectAtIndex:m_chooseNumber];
    FBKApiPower *chooseApi = (FBKApiPower *)myBleDevice.bleDevice;
    if (chooseApi == powerApi) {
        m_cmdInfoLab.text = [NSString stringWithFormat:@"%@",versionMap];
    }
}


/********************************************************************************
 * 方法名称：privateMacAddress
 * 功能描述：获取私有MAC地址
 * 输入参数：
 * 返回数据：
 ********************************************************************************/
- (void)privateMacAddress:(NSDictionary *)macMap andDevice:(id)bleDevice {
    FBKApiPower *powerApi = (FBKApiPower *)bleDevice;
    DeviceClass *myBleDevice = [m_deviceList objectAtIndex:m_chooseNumber];
    FBKApiPower *chooseApi = (FBKApiPower *)myBleDevice.bleDevice;
    if (chooseApi == powerApi) {
        m_cmdInfoLab.text = [NSString stringWithFormat:@"%@",macMap];
    }
}

- (void)deviceBaseInfo:(FBKApiBaseInfo *)baseInfo andDevice:(id)bleDevice {
}


/********************************************************************************
 * 方法名称：realTimePower
 * 功能描述：realTimePower
 * 输入参数：
 * 返回数据：
 ********************************************************************************/
- (void)realTimePower:(int)power withCadence:(int)cadence andDevice:(id)bleDevice {
    FBKApiPower *powerApi = (FBKApiPower *)bleDevice;
    DeviceClass *myBleDevice = [m_deviceList objectAtIndex:m_chooseNumber];
    FBKApiPower *chooseApi = (FBKApiPower *)myBleDevice.bleDevice;
    if (chooseApi == powerApi) {
        m_content.text = [NSString stringWithFormat:@"power:%i \ncadence:%i", power,cadence];
    }
}


- (void)currentPower:(FBKPowerModel *)powerModel andDevice:(id)bleDevice {
    FBKApiPower *powerApi = (FBKApiPower *)bleDevice;
    DeviceClass *myBleDevice = [m_deviceList objectAtIndex:m_chooseNumber];
    FBKApiPower *chooseApi = (FBKApiPower *)myBleDevice.bleDevice;
    if (chooseApi == powerApi) {
        NSString *baiUnit = @"%";
        NSMutableString *showString = [NSMutableString new];
        [showString appendFormat:@"DateTime: %@\n",powerModel.createTime];
        [showString appendFormat:@"Power: %i\n",powerModel.power];
        if (powerModel.leftBalance >= 0) {
            [showString appendFormat:@"Left Pedal Power Balance: %.1f%@\n",powerModel.leftBalance,baiUnit];
        }
        if (powerModel.rightBalance >= 0) {
            [showString appendFormat:@"Right Pedal Power Balance: %.1f%@\n",powerModel.rightBalance,baiUnit];
        }
        if (powerModel.accumulatedTorque >= 0) {
            [showString appendFormat:@"Accumulated Torque: %iN.m\n",powerModel.accumulatedTorque];
        }
        if (powerModel.wheelCount >= 0) {
            [showString appendFormat:@"Cumulative Wheel Revolutions: %li\n",powerModel.wheelCount];
        }
        if (powerModel.wheelTime >= 0) {
            [showString appendFormat:@"Last Wheel Event Time: %.3fs\n",powerModel.wheelTime/1024.0];
        }
        if (powerModel.realSpeed >= 0) {
            [showString appendFormat:@"Now Speed(%.3f): %.2fm/s\n",powerModel.whellDiameter,powerModel.realSpeed];
        }
        if (powerModel.realDistance >= 0) {
            [showString appendFormat:@"Diff Distance(%.3f): %.2fm\n",powerModel.whellDiameter,powerModel.realDistance];
        }
        if (powerModel.cadenceCount >= 0) {
            [showString appendFormat:@"Cumulative Crank Revolutions: %i\n",powerModel.cadenceCount];
        }
        if (powerModel.cadenceTime >= 0) {
            [showString appendFormat:@"Last Crank Event Time: %.3fs\n",powerModel.cadenceTime/1024.0];
        }
        if (powerModel.realCadence >= 0) {
            [showString appendFormat:@"Now Cadence: %irpm\n",powerModel.realCadence];
        }
        if (powerModel.maxForce > -65536) {
            [showString appendFormat:@"Maximum Force Magnitude: %iN\n",powerModel.maxForce];
        }
        if (powerModel.minForce > -65536) {
            [showString appendFormat:@"Minimum Force Magnitude: %iN\n",powerModel.minForce];
        }
        if (powerModel.maxTorque > -65536) {
            [showString appendFormat:@"Maximum Torque Magnitude: %.2fN.m\n",powerModel.maxTorque];
        }
        if (powerModel.minTorque > -65536) {
            [showString appendFormat:@"Minimum Torque Magnitude: %.2fN.m\n",powerModel.minTorque];
        }
        if (powerModel.maxAngle >= 0) {
            [showString appendFormat:@"Maximum Angle: %i°\n",powerModel.maxAngle];
        }
        if (powerModel.minAngle >= 0) {
            [showString appendFormat:@"Minimum Angle: %i°\n",powerModel.minAngle];
        }
        if (powerModel.topDeadSpotAngle >= 0) {
            [showString appendFormat:@"Top Dead Spot Angle Field: %i°\n",powerModel.topDeadSpotAngle];
        }
        if (powerModel.bottomDeadSpotAngle >= 0) {
            [showString appendFormat:@"Bottom Dead Spot Angle Field: %i°\n",powerModel.bottomDeadSpotAngle];
        }
        if (powerModel.accumulatedEnergy >= 0) {
            [showString appendFormat:@"Accumulated Energy: %.3fKJ\n",powerModel.accumulatedEnergy];
        }
        
        m_content.text = showString;
    }
}


- (void)setCrankLengthResult:(BOOL)status andDevice:(id)bleDevice {
    FBKApiPower *powerApi = (FBKApiPower *)bleDevice;
    DeviceClass *myBleDevice = [m_deviceList objectAtIndex:m_chooseNumber];
    FBKApiPower *chooseApi = (FBKApiPower *)myBleDevice.bleDevice;
    if (chooseApi == powerApi) {
        if (status) {
            m_cmdInfoLab.text = @"setCrankLength succeed";
        }
        else {
            m_cmdInfoLab.text = @"setCrankLength failed";
        }
    }
}


- (void)getCrankLength:(BOOL)status andValue:(double)value andDevice:(id)bleDevice {
    FBKApiPower *powerApi = (FBKApiPower *)bleDevice;
    DeviceClass *myBleDevice = [m_deviceList objectAtIndex:m_chooseNumber];
    FBKApiPower *chooseApi = (FBKApiPower *)myBleDevice.bleDevice;
    if (chooseApi == powerApi) {
        if (status) {
            m_cmdInfoLab.text = [NSString stringWithFormat:@"getCrankLength: %.1f",value];
        }
        else {
            m_cmdInfoLab.text = @"getCrankLength failed";
        }
    }
}


- (void)calibrationPowerResult:(BOOL)isSucceed andValue:(int)value andDevice:(id)bleDevice {
    FBKApiPower *powerApi = (FBKApiPower *)bleDevice;
    DeviceClass *myBleDevice = [m_deviceList objectAtIndex:m_chooseNumber];
    FBKApiPower *chooseApi = (FBKApiPower *)myBleDevice.bleDevice;
    if (chooseApi == powerApi) {
        if (isSucceed) {
            m_cmdInfoLab.text = [NSString stringWithFormat:@"calibration number: %i",value];
        }
        else {
            m_cmdInfoLab.text = @"calibration failed";
        }
    }
}


#pragma mark - **************************** 列表回调 *****************************
/********************************************************************************
 * 方法名称：numberOfSectionsInTableView
 * 功能描述：设置TableView的块数
 * 输入参数：
 * 返回数据：
 ********************************************************************************/
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}


/********************************************************************************
 * 方法名称：numberOfRowsInSection
 * 功能描述：设置TableView的行数
 * 输入参数：
 * 返回数据：
 ********************************************************************************/
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (tableView == m_deviceTableView) {
        return m_maxNumber;
    }
    return m_cmdArray.count;
}


/********************************************************************************
 * 方法名称：heightForRowAtIndexPath
 * 功能描述：设置TableView的行高
 * 输入参数：
 * 返回数据：
 ********************************************************************************/
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 50;
}


/********************************************************************************
 * 方法名称：heightForHeaderInSection
 * 功能描述：设置TableView的块的头UI的高度
 * 输入参数：
 * 返回数据：
 ********************************************************************************/
- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0;
}


/********************************************************************************
 * 方法名称：viewForHeaderInSection
 * 功能描述：设置TableView的块的头UI
 * 输入参数：
 * 返回数据：
 ********************************************************************************/
- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *headView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 320, 0)];
    headView.backgroundColor = [UIColor clearColor];
    
    UIView *lineB = [[UIView alloc]initWithFrame:CGRectMake(0, 0, 320, 0)];
    lineB.backgroundColor = [UIColor clearColor];
    [headView addSubview:lineB];
    
    return headView;
}


/********************************************************************************
 * 方法名称：cellForRowAtIndexPath
 * 功能描述：设置TableView的行UI
 * 输入参数：
 * 返回数据：
 ********************************************************************************/
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    static NSString *cellString = @"SkippingCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellString];
    if (cell == nil) {
        cell = [[UITableViewCell alloc]initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellString];
    }
    
    for (id view in cell.contentView.subviews) {
        [view removeFromSuperview];
    }
    
    cell.selectionStyle = UITableViewCellSelectionStyleGray;
    cell.contentView.backgroundColor = [UIColor clearColor];
    cell.backgroundColor = [UIColor clearColor];
    
    if (tableView == m_deviceTableView) {
        DeviceClass *myBleDevice = [m_deviceList objectAtIndex:indexPath.row];
        UILabel *info1Lab = [[UILabel alloc]initWithFrame:CGRectMake(10, 8, self.view.frame.size.width-20, 20)];
        info1Lab.textAlignment = NSTextAlignmentLeft;
        info1Lab.font = [UIFont systemFontOfSize:15];
        info1Lab.textColor = [UIColor blackColor];
        info1Lab.text = [NSString stringWithFormat:@"%@",myBleDevice.deviceName];
        [cell.contentView addSubview:info1Lab];
        
        UILabel *info2Lab = [[UILabel alloc]initWithFrame:CGRectMake(10, 28, 240, 20)];
        info2Lab.textAlignment = NSTextAlignmentLeft;
        info2Lab.font = [UIFont systemFontOfSize:10];
        info2Lab.textColor = [UIColor blackColor];
        info2Lab.text = myBleDevice.deviceId;
        [cell.contentView addSubview:info2Lab];
        
        UIImageView *chooseImg = [[UIImageView alloc] initWithFrame:CGRectMake(self.view.frame.size.width-40, 15, 20, 20)];
        chooseImg.backgroundColor = [UIColor clearColor];
        chooseImg.image = [UIImage imageNamed:@"img_choose.png"];
        chooseImg.hidden = YES;
        [cell.contentView addSubview:chooseImg];
        
        if (indexPath.row == m_chooseNumber) {
            chooseImg.hidden = NO;
        }
        
        UIView *myLine = [[UIView alloc] initWithFrame:CGRectMake(0, 49, self.view.frame.size.width, 1)];
        myLine.backgroundColor = [UIColor lightGrayColor];
        [cell.contentView addSubview:myLine];
        
        return cell;
    }
    
    UILabel *info1Lab = [[UILabel alloc]initWithFrame:CGRectMake(10, 0, self.view.frame.size.width-20, 50)];
    info1Lab.textAlignment = NSTextAlignmentLeft;
    info1Lab.font = [UIFont systemFontOfSize:15];
    info1Lab.textColor = [UIColor blackColor];
    info1Lab.text = [NSString stringWithFormat:@"%i、%@",(int)indexPath.row+1,[m_cmdArray objectAtIndex:indexPath.row]];
    [cell.contentView addSubview:info1Lab];
    
    UIView *myLine = [[UIView alloc] initWithFrame:CGRectMake(0, 49, self.view.frame.size.width, 1)];
    myLine.backgroundColor = [UIColor lightGrayColor];
    [cell.contentView addSubview:myLine];
    
    return cell;
}


/********************************************************************************
 * 方法名称：didSelectRowAtIndexPath
 * 功能描述：设置TableView的行的触发方法
 * 输入参数：
 * 返回数据：
 ********************************************************************************/
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    int myRow = (int)indexPath.row;
    
    if (tableView == m_deviceTableView) {
        m_chooseNumber = myRow;
        [tableView reloadData];
        [UIView animateWithDuration:0.3f animations:^{
            self->m_deviceTableView.frame = CGRectMake(self.view.frame.size.width, 80, self.view.frame.size.width, self.view.frame.size.height-80);
        }];
    }
    else {
        DeviceClass *myBleDevice = [m_deviceList objectAtIndex:m_chooseNumber];
        FBKApiPower *powerApi = (FBKApiPower *)myBleDevice.bleDevice;
        if (powerApi.isConnected) {
            if (myRow == 0) {
                [powerApi calibrationPower];
            }
            else if (myRow == 1) {
                [powerApi getCrankLength];
            }
            else if (myRow == 2) {
                [self setCrankLengthUI];
            }
            else if (myRow == 3) {
                [powerApi readDevicePower];
            }
            else if (myRow == 4) {
                [powerApi readFirmwareVersion];
            }
            else if (myRow == 5) {
                [powerApi readHardwareVersion];
            }
            else if (myRow == 6) {
                [powerApi readSoftwareVersion];
            }
            else if (myRow == 7) {
                [powerApi readSystemId];
            }
            else if (myRow == 8) {
                [powerApi readModelString];
            }
            else if (myRow == 9) {
                [powerApi readSerialNumber];
            }
            else if (myRow == 10) {
                [powerApi readManufacturerName];
            }
            else if (myRow == 11) {
                [powerApi getPrivateMacAddress];
            }
            else if (myRow == 12) {
                [powerApi getPrivateVersion];
            }
            else if (myRow == 13) {
                [powerApi enterOTAMode];
            }
        }
    }
}


- (void)setCrankLengthUI {
    UIAlertController *alertController = [UIAlertController alertControllerWithTitle:@"Set Crank Length" message:nil preferredStyle:UIAlertControllerStyleAlert];
    UIAlertAction *cancelAction = [UIAlertAction actionWithTitle:@"Cancel" style:UIAlertActionStyleCancel handler:nil];
    UIAlertAction *okAction = [UIAlertAction actionWithTitle:@"Done" style:UIAlertActionStyleDefault handler:^(UIAlertAction * _Nonnull action) {
        UITextField *inputField = alertController.textFields.firstObject;
        NSString *maxString = inputField.text;
        DeviceClass *myBleDevice = [self->m_deviceList objectAtIndex:self->m_chooseNumber];
        FBKApiPower *powerApi = (FBKApiPower *)myBleDevice.bleDevice;
        [powerApi setCrankLength:[maxString doubleValue]];
    }];
    [alertController addAction:cancelAction];
    [alertController addAction:okAction];
    [alertController addTextFieldWithConfigurationHandler:^(UITextField * _Nonnull textField) {
        textField.keyboardType = UIKeyboardTypeNumbersAndPunctuation;
    }];
    [self presentViewController:alertController animated:YES completion:nil];
}


@end
