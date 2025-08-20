import { deviceInfo } from '@kit.BasicServicesKit';
import {DeviceModel} from "../dataModel/DeviceModel";
import { DividerTmp } from '../dataModel/UIModel';

class DevicesName{
  getDevice(){
    let devicesModel:DeviceModel=new DeviceModel(
      deviceInfo. deviceType,
      deviceInfo.  manufacture,
    deviceInfo.  brand,
    deviceInfo.  marketName,
    deviceInfo.  productSeries,
    deviceInfo.  productModel,
    deviceInfo.  serial,
    deviceInfo.  bootloaderVersion,
    deviceInfo.  abiList,
    deviceInfo.  displayVersion,
    deviceInfo.  udid,
    deviceInfo.  ODID,
      )
    return devicesModel;
  }


}
export default new DevicesName();