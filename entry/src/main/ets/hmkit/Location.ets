import { geoLocationManager } from '@kit.LocationKit';
import { LocationModel } from '../hmkit/dataModel/LocationModel';
import comm from "../comm/Common";

import { Logger } from '../utils/Logger';
import { BusinessError } from '@kit.BasicServicesKit';
import { abilityAccessCtrl } from '@kit.AbilityKit';

class Location{
  private logger=new Logger("Location")
  getPreLocationPostion(){
    try{

      let location=geoLocationManager.getLastLocation();
      this.logger.debug("获取当前location："+location.latitude+"-"+location.longitude)
      this.getAddress({
        latitude:location.latitude,
        longitude:location.longitude
      })
    }catch (err){
      this. logger.error("未获取位置："+err)
    }
  }
  async getAddress(location:LocationModel){
    // try{
    //   let mapLocation: mapCommon.LatLng =
    //     await map.convertCoordinate(mapCommon.CoordinateType.WGS84,mapCommon.CoordinateType.GCJ02,{
    //       latitude:location.latitude,
    //       longitude:location.longitude
    //     });
    // }catch (err){
    //
    // }
  }
  getLocationPosition(): void {
    let request: geoLocationManager.SingleLocationRequest = {
      locatingPriority: comm.PRIORITY_LOCATING_SPEED,
      locatingTimeoutMs: comm.LOCATING_TIMEOUT_MS
    };
    geoLocationManager.getCurrentLocation(request).then((location: geoLocationManager.Location) => {
      this.logger.debug("获取当前location："+location.latitude+"-"+location.longitude)
      this.getAddress({
        latitude: location.latitude,
        longitude: location.longitude
      })
    }).catch((err: BusinessError) => {
      this.logger.error("获取位置失败："+JSON.stringify(err))

    });
  }

  getLocationPermission(context:Context,callBack:Function){
    let atManager = abilityAccessCtrl.createAtManager();
    try {
      atManager.requestPermissionsFromUser(context,
        ['ohos.permission.LOCATION', 'ohos.permission.APPROXIMATELY_LOCATION'])
        .then((data) => {
          this.logger.info(JSON.stringify(data));
          callBack(true)
        })
        .catch((err: BusinessError) => {
          this.logger.error(JSON.stringify(err));
          callBack(false)
        })
    } catch (err) {
      this.logger.error(JSON.stringify(err));
      callBack(false)
    }

  }

  getLastLocation():LocationModel{
    let latestLocation:LocationModel={
      latitude: 0,
      longitude: 0
    }
    try {
      let location = geoLocationManager.getLastLocation()

      if (latestLocation.latitude === 0 && latestLocation.longitude === 0) {
         this.getLocationPosition();
          let location = geoLocationManager.getLastLocation()
          latestLocation= {
          latitude: location.latitude,
          longitude: location.longitude
        }
        // 异常或尚未获取成功
        this.logger.error("定位数据无效或尚未获取！");
      } else {
         latestLocation= {
          latitude: location.latitude,
          longitude: location.longitude
        }
        this.logger.debug("定位成功，数据为: " + JSON.stringify(latestLocation));
      }
      this. logger.debug("lastLocation："+JSON.stringify(latestLocation));
    } catch (err) {

      console.error("errCode:" + JSON.stringify(err));
      this.getLocationPosition();
    }
    return latestLocation
  }

  checkLocationEnabled():boolean{
    let isEnable:boolean=false;
    try {
      let locationEnabled = geoLocationManager.isLocationEnabled();
      this.logger.debug("locationEnabled："+locationEnabled);
      isEnable=locationEnabled;
    } catch (err) {
      console.error("errCode:" + err.code + ", message:"  + err.message);
    }
    return isEnable;
  }

  getGeoAddress(){
    try {
      let isAvailable = geoLocationManager.isGeocoderAvailable();
      this.logger.debug("getGeoAvailable："+isAvailable)
      if(isAvailable){
        let reverseGeocodeRequest:geoLocationManager.ReverseGeoCodeRequest = {"latitude": 31.12, "longitude": 121.11, "maxItems": 1};
        geoLocationManager.getAddressesFromLocation(reverseGeocodeRequest, (err, data) => {
          if (err) {
            console.log('getAddressesFromLocation err: ' + JSON.stringify(err));
          } else {
            console.log('getAddressesFromLocation data: ' + JSON.stringify(data));
          }
        });
      }
    } catch (err) {
      console.error("errCode:" + JSON.stringify(err));
    }
  }
  getGeoLocation(){
    try {
      let isAvailable = geoLocationManager.isGeocoderAvailable();
      if(isAvailable){
        let geocodeRequest:geoLocationManager.GeoCodeRequest = {"description": "上海市浦东新区xx路xx号", "maxItems": 1};
        geoLocationManager.getAddressesFromLocationName(geocodeRequest, (err, data) => {
          if (err) {
            console.log('getAddressesFromLocationName err: ' + JSON.stringify(err));
          } else {
            console.log('getAddressesFromLocationName data: ' + JSON.stringify(data));
          }
        });
      }
    } catch (err) {
      console.error("errCode:" + JSON.stringify(err));
    }
  }
}

export default new Location();