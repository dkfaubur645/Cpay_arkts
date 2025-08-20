import WSocket from "../network/WebsocketCreate";
import { webSocket } from '@kit.NetworkKit';
import comm from '../comm/Common';
import { Logger } from '../utils/Logger';
import ParseAuthModel from "../parse/ParseData";
import { BusinessError } from '@kit.BasicServicesKit';
import { WebSocketResModel } from '../dataModel/AuthResModel';
import dataPreference from "../storage/DataPreferences";
import { router } from '@kit.ArkUI';
import deviceName from "../system/DevicesName";
class AuthWebSocket{
  private logger=new Logger("AuthWebSocket")
  private TAG:string="Websocket--：";

   qrLogin(context:Context,session_id:string){
     let url=comm.WEBSOCKET_URL + session_id + "/?role=Gener";
     let ws = webSocket.createWebSocket();
     let promise=WSocket.connect_webSocket(ws,url)
     promise.then((value: boolean) => {
      if(value){
        WSocket.on_open_webSocket(ws,(callback:Object)=> {
          if (!callback) {
            ws.off("open")
          }
           let sendMap:object=new Map();
            sendMap['type']="waiting";
            sendMap['session_id']=session_id;
            sendMap['statusCode']=201;
            sendMap['message']="websocket open SUCCESS"
            sendMap['user_agent']=deviceName.getDevice()
          ws.send(JSON.stringify(sendMap), (err: BusinessError, value: boolean) => {
            if (!err) {
           this.logger.debug(this.TAG+"completed send success："+JSON.stringify(sendMap));
            } else {
              this.logger.error(this.TAG+"send fail, err:" + JSON.stringify(err));
              ws.off("message")
            }
          })
        });

        WSocket.on_message_websocket(ws, (callback: Object) => {
            if (callback) {
              this.logger.debug(this.TAG + "on message, message"+callback as string);
              let webResult: WebSocketResModel = ParseAuthModel.getWebSocketRes(callback as string)
              if (webResult.statusCode === 201&&['approved', 'Approved'].includes(webResult.type)) {
                this.logger.debug(this.TAG + "收到成功message:" +session_id+":"+ (callback as string));
                this.logger.debug(this.TAG + "用户状态：" + webResult.type)
                let user_id = webResult.detailData?.['user_id'] as string
                let send_data: Map<string,Object>=new Map();
                send_data['type'] = "completed";
                send_data['user_id'] = user_id;
                send_data["statusCode"]=201;
                send_data['session_id']=session_id;
                send_data['message']="QR access login success."
                ws.send(JSON.stringify(send_data), (err: BusinessError, value: boolean) => {
                  if (!err) {
                    this.logger.debug(this.TAG+"send success："+JSON.stringify(send_data));
                    dataPreference.preferenceInit(context,comm.LoginSuccessDataName);
                    dataPreference.saveData(comm.loginSuccessKey,webResult.detailData);

                  } else {

                    ws.off("message")
                    this.logger.error(this.TAG+"send fail, err:" + JSON.stringify(err));
                  }
                })

              }

              if (webResult.statusCode === 201&&['completed', 'Completed'].includes(webResult.type)){
                router.replaceUrl({url:comm.MainPage});
                this.logger.debug(this.TAG + "服务器发送成功：" + webResult.type)
                ws.close()
              }

            }
          });

        }
     }).catch((err:string) => {
       this.logger.error(this.TAG+"connect fail, error:" + JSON.stringify(err))
     });

   }

}

export default new AuthWebSocket()