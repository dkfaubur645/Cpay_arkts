import { wearEngine } from '@kit.WearEngine';
import { BusinessError } from '@kit.BasicServicesKit';

class WearEngineView{

  getConnectedDevices(context:Context):wearEngine.Device[]{
    // 步骤1：获取DeviceClient对象
    // getContext(this) 表示应用上下文Context对象
    let deviceClient: wearEngine.DeviceClient = wearEngine.getDeviceClient(context);
    // 创建一个设备列表用于存储返回的设备
    let deviceList: wearEngine.Device[] = [];
    // 步骤2：调用getConnectedDevices方法，查询用户是否有已连接的穿戴设备
    deviceClient.getConnectedDevices().then(devices => {
      // 处理返回的设备列表
      deviceList = devices ;
      console.info(`Succeeded in getting deviceList, deviceList number is ${deviceList.length}`);
    }).catch((error: BusinessError) => {
      // 处理调用失败时捕获到的异常
      console.error(`Failed to get deviceList. Code is ${error.code}, message is ${error.message}`);
    })
    return deviceList;
  }
  getWearPermission(context:Context){
    let authClient: wearEngine.AuthClient = wearEngine.getAuthClient(context);

    // 步骤2：基于需要用户授权的权限定义权限请求类
    let request: wearEngine.AuthorizationRequest = {
      permissions: [wearEngine.Permission.USER_STATUS]
    }

    // 步骤3：请求用户授权
    authClient.requestAuthorization(request).then(result => {
      console.info(`Succeeded in requesting authorize, authorized permissions is ${result.permissions}`);
    }).catch((error: BusinessError) => {
      console.error(`Failed to request authorize. Code is ${error.code}, message is ${error.message}`);
    })
  }
  checkWearPermission(context:Context){
    let authClient: wearEngine.AuthClient = wearEngine.getAuthClient(context);

    // 步骤2：调用API查询已授权权限
    authClient.getAuthorization().then(result => {
      console.info(`Succeeded in getting authorized permissions, authorized permissions is ${result.permissions}`);
    }).catch((error: BusinessError) => {
      console.error(`Failed to get authorized permissions. Code is ${error.code}, message is ${error.message}`);
    })
  }
}

export default new WearEngineView();