import { webSocket } from '@kit.NetworkKit';
import { Logger } from '../utils/Logger';
import { BusinessError, print } from '@kit.BasicServicesKit';
import comm from '../comm/Common';
import { WebSocketResModel} from "../dataModel/AuthResModel";
import ParseAuthModel from "../parse/ParseData";
import Err from "../utils/ErrorRes";
import dataPreference from "../storage/DataPreferences";
class Websocket{
  private logger=new Logger("Websocket")
  private TAG:string="Websocket--：";
  private  defaultIpAddress:string='';
  private  web_header:Map<string,Object>=new Map();
  private  web_proxy: Map<string,Object>=new Map();
  private send_data: Map<string,Object>=new Map();
  private  loginStatus:boolean=false;

  connect(session_id:string):boolean {
    this.defaultIpAddress = comm.WEBSOCKET_URL + session_id + "/?role=Gener";

    let ws = webSocket.createWebSocket();

    try {
      ws.on('open', (err: BusinessError, value: Object) => {
        if (err != undefined) {
          this.logger.debug(JSON.stringify(err));
          return;
        }
        this. logger.debug(this.TAG+"启动websocket："+JSON.stringify(value))

      });
      ws.on('message', (error: BusinessError, value: string | ArrayBuffer) => {
        this. logger.debug(this.TAG+"on message, message:" + value);

         let webResult:WebSocketResModel=ParseAuthModel.getWebSocketRes(value as string)
        this. logger.debug(this.TAG+"获取device："+session_id)
          if(webResult.statusCode===201){
            this.  logger.debug(this.TAG+"用户状态："+webResult.type)
            let user_id=webResult.detailData?.['user_id'] as string
            this.send_data['type'] = "completed";
            this.send_data['user_id']=user_id;
              ws.send(JSON.stringify(this.send_data), (err: BusinessError, value: boolean) => {
                if (!err) {
                  this.  logger.debug(this.TAG+"completed send success");
                } else {
                  this.   logger.error(this.TAG+"send fail, err:" + JSON.stringify(err));
                }
              })

            this. logger.debug(this.TAG+"获取到用户登录成功信息："+   JSON.stringify(this.loginStatus));
          }else {
            this. logger.error(this.TAG+"waiting scan failed:" + JSON.stringify(error));
          }
      })
      ws.on('close', (err: BusinessError, value: webSocket.CloseResult) => {
        console.log(this.TAG+"on close, code is " + value.code + ", reason is " + value.reason);
      });
      ws.on('error', (err: BusinessError) => {
        console.log(this.TAG+"on error, error:" + JSON.stringify(err));
      });
      ws.connect(this.defaultIpAddress, {}, (err: BusinessError, value: boolean) => {
        if (!err) {
          this. logger.debug(this.TAG+"connect success")
        } else {
          this.  logger.error(this.TAG+"connect fail, err:" + JSON.stringify(err))
        }
      })
    } catch (err) {
      this. logger.error(this.TAG+"connect failed:" + JSON.stringify(err))
    }
  return this.loginStatus;
  }
    connect_webSocket(ws:webSocket.WebSocket,url:string){
     let promise =  ws.connect(url)
      return promise;
    }
    on_open_webSocket(ws:webSocket.WebSocket,callback:(success: Object) => void) {
      try {
        ws.on('open', (err: BusinessError, value: Object) => {
          if (err != undefined) {
            this.  logger.debug(JSON.stringify(err));
            callback(false)
            return;
          }
          this.logger.debug(this.TAG+"启动websocket："+JSON.stringify(value))
          callback(value)
        });

    }catch (err){
        this. logger.debug(this.TAG+"启动websocket失败："+JSON.stringify(err))
        callback(false)
      }
   }
   on_message_websocket(ws:webSocket.WebSocket,callback:(success:Object)=>void){
    let nullMessage:string="";
     try{
       ws.on('message', (error: BusinessError, value: string | ArrayBuffer) => {
         if (error != undefined) {
           this.  logger.debug(JSON.stringify(error));
           callback(nullMessage);
           return;
         }
         callback(value);
       });
     }catch (err){
       this. logger.debug(this.TAG+"message failed"+JSON.stringify(err));
       callback(nullMessage);
     }
   }
   send_webSocket(ws:webSocket.WebSocket,data:string,callback:(success:boolean)=>void){
    ws.send(data,(err: BusinessError, status: boolean)=>{
        if(err){
          this. logger.debug(this.TAG+"send success:--"+data);
          callback(status);
        }else {
          this.   logger.debug(this.TAG+"send failed:--"+JSON.stringify(err));
          callback(status);
        }
    });
   }
   close_webSocket(ws:webSocket.WebSocket,callback:(success:boolean)=>void){
     ws.close((err: BusinessError) => {
       if (!err) {
         console.log("close success")
         callback(true)
       } else {

         console.log("close fail, err is " + JSON.stringify(err))
         callback(false)
       }
     });
   }

}
export default new Websocket()