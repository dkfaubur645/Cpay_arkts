import {AuthResModel,AuthResLogSuccessModel,GenCodeModel,WebSocketResModel} from '../dataModel/AuthResModel'
 class Err{
   readonly REQUEST_FAILED="请求失败";
   readonly PARSE_FAILED="解析失败";
   readonly GEN_PARSE_ERR_MESSAGE='QR请求解析失败';
   readonly REQUEST_FAILED_MESSAGE="服务器异常";

  parseAuth(err:Object):AuthResModel{
    let errMessage="解析失败";
    let parseErrCode=500;
    let parseErrResultCode=2009
    let authResModel:AuthResModel= new AuthResModel(parseErrCode,
      parseErrResultCode,errMessage,err)
    return authResModel;
  }

  parseGenCode():GenCodeModel{

    let err_session_key="";
    let err_access_token=""
    let err_time=0
    let authResModel:GenCodeModel= new GenCodeModel(err_session_key,
      err_access_token,err_time)
    return authResModel;
  }
  parseLogin():AuthResLogSuccessModel{
    let user_id:string="";
    let access_token:string="";
    let refresh_token:string="";
    let id_token:string="";
    let token_type:string="";
    let expires_at:string="";
    let authResModel:AuthResLogSuccessModel= new AuthResLogSuccessModel(user_id,
      access_token,refresh_token,id_token,token_type,expires_at)
    return authResModel;
  }

  parseWebSocket(err:object):WebSocketResModel{
    let statusCode:number=500;
    let message:string="解析异常";
    let type:string="timeout"
    let webSocketModel:WebSocketResModel=new WebSocketResModel(statusCode,type,message,err)
    return webSocketModel
  }
}

export  default new Err();