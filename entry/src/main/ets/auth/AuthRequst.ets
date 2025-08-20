import HttpCreate from "../network/HttpCreate";
import comm from "../comm/Common";
import ParseAuthModel from '../parse/ParseData';
import AlertDialog from '../utils/Dialog';
import { Logger } from '../utils/Logger';
import Err from '../utils/ErrorRes';
import { AuthResModel,GenCodeModel,AuthResLogSuccessModel } from "../dataModel/AuthResModel";
import { http } from '@kit.NetworkKit';
import { LoginParm, ResParm } from '../dataModel/HandlerData';
import UserLoginModel from '../dataModel/UserLoginModel';
import { Base64 } from '@ohos/base64';
import Verity from '../comm/VerityLogin';

import LoginModel from '../dataModel/LoginModel';
import { accessValidModel,PersonModel } from '../dataModel/PersonModel';
import { router } from '@kit.ArkUI';
import { NoticeModel ,UserOperationModel} from '../dataModel/NoticeModel';
import DevicesName from '../system/DevicesName';
import { hilog } from '@kit.PerformanceAnalysisKit';

interface DeviceInfo {
  os_version: Object;
  device_model: string;
  browser: string;
}

interface PushDevice {
  device_token: string;
  device_type: string;
  subscribed: boolean;
  is_active: boolean;
  device_info: DeviceInfo;
}

interface PushDevicePayload {
  user_id: string;
  push_device: PushDevice;
}
interface GetNoticeResponse {
  notifications: NoticeModel[];
}
interface operationResponse{
  notification_id: number;
  action:string,
  isRead:boolean,
  isCollected:boolean
}
class AuthRequest{
   private logger=new Logger("AuthRequest");
   requestGenQr(context:UIContext,callback:Function){
     let genSuccess: GenCodeModel = Err.parseGenCode();
     HttpCreate.setMethod("GET");
     HttpCreate.setUrl(comm.GEN_QR_URL)
     let promise = HttpCreate.request();
     promise.then(async (data: http.HttpResponse) => {
         if(data.responseCode===200){
           let requestQrData =ParseAuthModel.getAuthResponse(data.result as string)
           if (requestQrData.statusCode === 500) {
             AlertDialog.show(context, Err.PARSE_FAILED, Err.GEN_PARSE_ERR_MESSAGE)
           }
           if (requestQrData.statusCode !== 201) {
             AlertDialog.show(context, requestQrData.message, JSON.stringify(requestQrData.detailData))
           } else {
             genSuccess=ParseAuthModel.getGenSuccess(JSON.stringify(requestQrData.detailData))
             this.logger.debug("获取Gen：" + genSuccess as string);
             callback(genSuccess)
             AlertDialog.show(context, requestQrData.message, JSON.stringify(requestQrData.detailData))

           }
         } else {

           AlertDialog.show(context, Err.REQUEST_FAILED, Err.REQUEST_FAILED_MESSAGE)
         }



     }).catch((err:Error)=>{
       this.   logger.debug("解析失败结果：" + JSON.stringify(err));
       AlertDialog.show(context, Err.REQUEST_FAILED, JSON.stringify(err));
     })
     callback(genSuccess)
   }

   requestLoginPassword(context:UIContext,callback:Function){
     let loginFailed:AuthResLogSuccessModel=Err.parseLogin();
     HttpCreate.setUrl(comm.LOGIN_VERITY_URL);
     let _data:Map<string,Object>=new Map();
     let _header:Map<string,Object>=new Map();
     _data['login_id']="";
     _data['login_type']="email";
     _data['password']="";
     HttpCreate.setMethod("POST")
     HttpCreate.setExtraData(_data);
     let promise = HttpCreate.request();
     promise.then(async (data: http.HttpResponse) => {

     }).catch((err:Error)=>{
       AlertDialog.show(context, Err.REQUEST_FAILED, JSON.stringify(err));
     })

  }
  requestAccessTokenValid(
    context: UIContext,
    user_id: string,
    access_token: string,
    callback: (status: PersonModel) => void
  ) {
    let _data:Map<string,Object>=new Map();
    let _header:Map<string,Object>=new Map();
    HttpCreate.setUrl(comm.CHECK_TOKEN_VALID_URL);
    _data['user_id'] = user_id;
    _header['Authorization'] = 'Bearer ' + access_token;
    HttpCreate.setMethod("POST");
    HttpCreate.setExtraData(_data);
    HttpCreate.setHeader(_header);

    let promise = HttpCreate.request();
    promise.then(async (data: http.HttpResponse) => {
      if (data.responseCode === 200) {
        let requestQrData = ParseAuthModel.getAuthResponse(data.result as string);
        if (requestQrData.statusCode === 201) {
          let detailData = requestQrData.detailData as accessValidModel;

          this.logger.debug("获取到token状态：" + JSON.stringify(requestQrData.detailData));
          const tokenStatus = detailData.is_active;
          let accessTime = detailData.expires_at as string;
          let personInfo=detailData.person_info

          callback(personInfo);

          const expiresAt = new Date(accessTime);
          // 获取当前时间
          const currentTime = new Date();
          const diffInMs = expiresAt.getTime() - currentTime.getTime();
          const diffInSeconds = Math.floor(diffInMs / 1000);
          this.logger.debug("剩余时间：" + JSON.stringify(diffInSeconds));
        }
      }
    }).catch((err: Error) => {
      AlertDialog.show(context, Err.REQUEST_FAILED, JSON.stringify(err));

    });
  }

  requestAccessTokenValidEx(
    user_id: string,
    access_token: string
  ): Promise<PersonModel | null> {
    return new Promise((resolve) => {
      let _data:Map<string,Object>=new Map();
      let _header:Map<string,Object>=new Map();
      HttpCreate.setUrl(comm.CHECK_TOKEN_VALID_URL);
      _data['user_id'] = user_id;
      _header['Authorization'] = 'Bearer ' + access_token;
      HttpCreate.setMethod("POST");
      HttpCreate.setExtraData(_data);
      HttpCreate.setHeader(_header);

      let promise = HttpCreate.request();

      promise.then((data: http.HttpResponse) => {
        if (data.responseCode === 200) {
          let requestQrData = ParseAuthModel.getAuthResponse(data.result as string);

          if (requestQrData.statusCode === 201) {
            let detailData = requestQrData.detailData as accessValidModel;
            let personInfo: PersonModel = detailData.person_info;
            let accessTime = detailData.expires_at as string;
            this.logger.debug("获取到token状态：" + JSON.stringify(personInfo));

            const expiresAt = new Date(accessTime);
            // 获取当前时间
            const currentTime = new Date();
            const diffInMs = expiresAt.getTime() - currentTime.getTime();
            const diffInSeconds = Math.floor(diffInMs / 1000);
            this.logger.debug("剩余时间：" + JSON.stringify(diffInSeconds));
            // ✅ 返回 personInfo 对象
            resolve(personInfo);
            return;
          }
        }

        // 没有符合条件的数据，返回 null
        resolve(null);
      }).catch((err: Error) => {

        resolve(null);
      });
    });
  }


  logout(loginParm: LoginModel,callBack:Function){
    if(loginParm){
      let _data:Map<string,Object>=new Map();
      let _header:Map<string,Object>=new Map();
      let idToken=loginParm.id_token;
      let userLogin:UserLoginModel=this.getUserLogin(idToken);
      let token_bearer:string="Bearer "+loginParm.access_token;

      _header['Authorization']=token_bearer;
      this.logger.debug("打印user："+userLogin.login_id)
      _data['login_id']=userLogin.login_id;
      _data['login_type']=userLogin.login_type;
      this.logger.debug("打印信息："+JSON.stringify(_data))
      this.logger.debug("打印信息2："+JSON.stringify(_header))
      HttpCreate.setHeader(_header)
      HttpCreate.setUrl(comm.LOGOUT_URL)
      HttpCreate.setMethod("POST");
      HttpCreate.setExtraData(_data);
      let promise= HttpCreate.request();
      promise.then(async (data:http.HttpResponse)=>{
        if(data.responseCode==200) {
          let sucData:ResParm=ParseAuthModel.handleResponse(data.result as string)
          this.logger.debug("退出信息："+JSON.stringify(sucData))
          if(sucData.getStatusCode()===201){
            this.logger.debug("退出成功："+sucData.getDetailData())
            callBack(true);
          }else {
            callBack(false);
          }
        }
      }).catch((err:Error)=>{
        this.logger.debug("退出异常："+JSON.stringify(err))
        callBack(false);
      })
    }

  }



  refresh_token(loginParm: LoginModel):Promise<LoginModel | null>{

    return new Promise((resolve) => {
      if(loginParm){
        let refreshToken=loginParm.refresh_token;
        let idToken=loginParm.id_token;
        let _data:Map<string,Object>=new Map();
        let _header:Map<string,Object>=new Map();
        this.logger.debug('获取到刷新值刷新啊啊啊啊啊：:' + loginParm.refresh_token.length);
          _header['Authorization']="refresh_token";
          let userLogin:UserLoginModel=this.getUserLogin(idToken);
          _data['login_type']=userLogin.login_type;
          _data['login_id']=userLogin.login_id;
          _data['refresh_token']=refreshToken;
          HttpCreate.setHeader(_header);
          HttpCreate.setUrl(comm.REFRESH_URL);
          HttpCreate.setMethod("POST");
          HttpCreate.setExtraData(_data);
          let promise= HttpCreate.request();
          promise.then(async (data:http.HttpResponse)=>{
            if(data.responseCode==200) {
              this.logger.debug('获取正确信息:' + JSON.stringify(data.result));
              let sucData:ResParm=ParseAuthModel.handleResponse(data.result as string)
              if(sucData.getStatusCode()===201){

                let loginSuc=ParseAuthModel.handlerLoginSuccessEX(JSON.stringify(sucData.getDetailData()))
                resolve(loginSuc);

              }else {
                router.replaceUrl({url:comm.QrcodePage})
                this.logger.debug('获取正确信息:' + JSON.stringify(sucData.getDetailData()));


              }
              this.logger.debug('获取正确信息:' + JSON.stringify(sucData.getDetailData()));

            }
          }).catch((err:Error)=>{
            this.logger.debug('获取错误信息:' + JSON.stringify(err));

          })

      }
    })
  }

  refresh_token_callback(loginParm: LoginModel){
    if(loginParm){
      let refreshToken=loginParm.refresh_token;
      let idToken=loginParm.id_token;
      let _data:Map<string,Object>=new Map();
      let _header:Map<string,Object>=new Map();
      let expTime=loginParm.expires_at;
      if(!Verity.isCheckExpiration(JSON.stringify(expTime))){
        _header['Authorization']="refresh_token";
        let userLogin:UserLoginModel=this.getUserLogin(idToken);
        _data['login_type']=userLogin.login_type;
        _data['login_id']=userLogin.login_id;
        _data['refresh_token']=refreshToken;
        HttpCreate.setHeader(_header);
        HttpCreate.setUrl(comm.REFRESH_URL);
        HttpCreate.setMethod("POST");
        HttpCreate.setExtraData(_data);
        let promise= HttpCreate.request();
        promise.then(async (data:http.HttpResponse)=>{
          if(data.responseCode==200) {
            this.logger.debug('获取正确信息:' + JSON.stringify(data.result));
            let sucData:ResParm=ParseAuthModel.handleResponse(data.result as string)

            if(sucData.getStatusCode()===201){

              let loginSuc:LoginParm=ParseAuthModel.handlerLoginSuccess(JSON.stringify(sucData.getDetailData()))
              callback(loginSuc);

            }else {
              this.logger.debug('获取正确信息:' + JSON.stringify(sucData.getDetailData()));


            }
            this.logger.debug('获取正确信息:' + JSON.stringify(sucData.getDetailData()));
          }
        }).catch((err:Error)=>{
          this.logger.debug('获取错误信息:' + JSON.stringify(err));
        })
      }
    }

  }


  getUserLogin(idToken:string):UserLoginModel{
    let login_id:string='';
    let login_type:string='email';
    try{
      let headerObj = decodeJwt(idToken);
      this.logger.debug("当前获取到的User："+JSON.stringify(headerObj))
      login_id=(headerObj as object)?.['login_id'];
      login_type=(headerObj as object)?.['login_type'];
    } catch (err) {
      login_id='';
      login_type='email';
    }
    return new UserLoginModel(login_id,login_type);

  }


  async  sendPushDevice(userId: string,push_token:string) {
     let devicesInfo=DevicesName.getDevice()
    let map:Map<string,Object>=new Map();
    let _header:Map<string,Object>=new Map();

    map["user_id"]=userId;
    map["push_device"] =({
      device_token: push_token,
      device_type: "huawei",
      subscribed: true,
      is_active: true,
      device_info: {
        os_version: devicesInfo.displayVersion,
        device_model: devicesInfo.productModel,
        browser: devicesInfo.brand,
      }
    }) as  PushDevice;

  // 配置请求
  HttpCreate.setHeader(_header);
  HttpCreate.setUrl(comm.GET_TOKEN_URL);  // 你后端对应的接口路径
  HttpCreate.setMethod("POST");
  HttpCreate.setExtraData(map);
  const promise = HttpCreate.request();
  promise.then(async (response: http.HttpResponse) => {
    this.logger.info("设备信息上传成功", JSON.stringify(response.result));
  }).catch((error: Error) => {
    this.logger.error("设备信息上传失败", JSON.stringify(error));
  });

   }
  mapToObject(map: Map<string, Object>): Record<string, Object> {
    const obj: Record<string, Object> = {};
    map.forEach((value, key) => {
      obj[key] = value;
    });
    return obj;
  }

  async getNotification(userId: string,access_token:string):Promise<NoticeModel[] | null >{
     let new_url=comm.GET_NOTICE+"?user="+userId;
     let _header:Map<string,Object>=new Map();
     let token_bearer:string="Bearer "+access_token;
     _header['Authorization']=token_bearer;
    hilog.debug(0x0000, "getNotification", 'header: %{public}d %{public}s', 200, JSON.stringify(_header));
     HttpCreate.setHeader(_header);
     HttpCreate.setUrl(new_url);  // 你后端对应的接口路径
     HttpCreate.setMethod("GET");
     try {
       const data: http.HttpResponse = await HttpCreate.request();
       hilog.debug(0x0000, "getNotification", ' get data message: %{public}d %{public}s', 200, JSON.stringify(data.result));

       if (data.responseCode === 200) {
         const noticeResult = ParseAuthModel.getAuthResponse(data.result as string);
         if (noticeResult.statusCode === 201) {
           let noticeList=noticeResult.detailData as GetNoticeResponse;
           return noticeList.notifications

         } else {
           this.logger.error("Store creation failed: " + noticeResult.message);
           return null;
         }
       } else {
         this.logger.error("Server responded with error: " + JSON.stringify(data.result));
         return null;
       }
     } catch (err) {
       this.logger.error("find nearby failed:" + JSON.stringify(err));
       return null;
     }
   }

  async userDoOperation(userOperation:UserOperationModel):Promise<operationResponse | null >{
      let new_url=comm.GET_NOTICE+"/"+userOperation.id+"/"+userOperation.action+"/";
      let _header:Map<string,Object>=new Map();
      let map:Map<string,Object>=new Map();
      map['user_id']=userOperation.user_id;
      let token_bearer:string="Bearer "+userOperation.access_token;
      _header['Authorization']=token_bearer;
      hilog.debug(0x0000, "getNotification", 'header: %{public}d %{public}s', 200, JSON.stringify(_header));
      HttpCreate.setHeader(_header);
      HttpCreate.setExtraData(map)
      HttpCreate.setUrl(new_url);  // 你后端对应的接口路径
      HttpCreate.setMethod("POST");
      try {
        const data: http.HttpResponse = await HttpCreate.request();
        hilog.debug(0x0000, "getNotification", ' get data message: %{public}d %{public}s', 200, JSON.stringify(data.result));

        if (data.responseCode === 200) {
          const noticeResult = ParseAuthModel.getAuthResponse(data.result as string);
          if (noticeResult.statusCode === 201) {
            let operation=noticeResult.detailData as operationResponse;
            return operation

          } else {
            this.logger.error("Store creation failed: " + noticeResult.message);
            return null;
          }
        } else {
          this.logger.error("Server responded with error: " + JSON.stringify(data.result));
          return null;
        }
      } catch (err) {
        this.logger.error("find nearby failed:" + JSON.stringify(err));
        return null;
      }
   }
}



function decodeJwt(jwtToken: string): object {
  let userData:object=new Map();
  try{
    let parts: Array<string> = jwtToken.split('.');
    if (parts.length!== 3) {
      throw new Error("Invalid JWT format");
    }

    // 解码头部
    // 解码头部
    let headerEncoded: string = parts[0] + '='.repeat((4 - parts[0].length % 4) % 4);
    let headerBytes: ArrayBuffer = Base64.decode(headerEncoded);
    let header: string = String.fromCharCode(...new Uint16Array(headerBytes));
    let headerObj: object = JSON.parse(header);
    // 解码有效载荷
    let payloadEncoded: string = parts[1] + '='.repeat((4 - parts[1].length % 4) % 4);
    let payloadBytes: ArrayBuffer = Base64.decode(payloadEncoded);
    let payload: string = String.fromCharCode(...new Uint16Array(payloadBytes));
    let payloadObj: object = JSON.parse(payload);
    // 签名部分不进行解码，因为它是用于验证的
    let signature: string = parts[2];
    userData=payloadObj;
  } catch (err) {

  }
  return userData;
}


export default new AuthRequest();

function callback(loginSuc: LoginParm) {
  throw new Error('Function not implemented.');
}
