import { AuthResModel,GenCodeModel,AuthResLogSuccessModel ,WebSocketResModel} from "../dataModel/AuthResModel";
import { LoginParm, ResParm } from '../dataModel/HandlerData';
import LoginModel from '../dataModel/LoginModel';
import Err from "../utils/ErrorRes";
import { Logger } from '../utils/Logger';
interface responseData {
  statusCode: number;
  resultCode: number;
  message: string;
  detailData: string;
}
interface  genQrCodeSuccess{
  session_key:string;
  access_token:string;
  expiration_time:number;
}
interface loginSuccessData{
  user_id:string;
  access_token:string;
  refresh_token:string;
  id_token:string;
  token_type:string;
  expires_at:string;
}
interface loginSuccess{
  user_id:number;
  access_token:string;
  refresh_token:string;
  id_token:string;
  token_type:string;
  expires_at:string;
}
 class ParseAuthModel{
  private logger=new Logger("ParseAuthModel")
  getAuthResponse(data: string):AuthResModel{
    try {

      let parsedData: responseData = JSON.parse(data) as responseData;
      let authResModel= new AuthResModel(parsedData.statusCode,
        parsedData.statusCode,parsedData.message,parsedData.detailData
      )
      return authResModel;

    } catch (error) {
      let authResModel=Err.parseAuth(error);
      return authResModel;
    };
  }
  getGenSuccess(data:string):GenCodeModel{
    try {
      let parsedData: genQrCodeSuccess = JSON.parse(data) as genQrCodeSuccess;
      let genCodeModel= new GenCodeModel(parsedData.session_key,
        parsedData.access_token,parsedData.expiration_time,
      )
      return genCodeModel;

    } catch (error) {
      let genCodeModel=Err.parseGenCode();
      return genCodeModel;
    };
  }

  getAuthLoginSuccess(data:string):AuthResLogSuccessModel{
    try {
      let parsedData: loginSuccessData = JSON.parse(data) as loginSuccessData;
      let loginData= new AuthResLogSuccessModel(
        parsedData.user_id,
        parsedData.access_token,
        parsedData.refresh_token,
        parsedData.id_token,
        parsedData.token_type,
        parsedData.expires_at
      )
      return loginData;

    } catch (error) {
      let loginData=Err.parseLogin();
      return loginData;
    };
  }


  getWebSocketRes(data:string):WebSocketResModel{
    try{
      let webSocketSuccess: WebSocketResModel=JSON.parse(data)
      return webSocketSuccess
    }catch (err){
      let webSocketErr=Err.parseWebSocket(err)
      return webSocketErr
    }
  }
  handleQrResponse( data: string):ResParm {
    let resParm=new ResParm() as ResParm;
    try {

      let parsedData: responseData = JSON.parse(data) as responseData;
      resParm.setStatusCode(parsedData.statusCode);
      resParm.setResultCode(parsedData.resultCode);
      resParm.setMessage(parsedData.message);
      resParm.setDetailData(parsedData.detailData);

    } catch (error) {
      parseFailed(resParm,error);
    };

    return resParm;
  }


  handleResponse(getData: string):ResParm{
    let resParm=new ResParm() as ResParm;

    try{
      let susParseData: responseData = JSON.parse(getData);
      let  result: responseData = susParseData;
      resParm.setStatusCode(result.statusCode);
      resParm.setResultCode(result.resultCode);
      resParm.setMessage(result.message);
      resParm.setDetailData(result.detailData)

    }catch (error) {
      parseFailed(resParm,error);
    };
    return resParm;
  }

  handlerLoginSuccess(getData:string):LoginParm{
    let loginParm=new LoginParm() as LoginParm;
    try{
      let susParseData: loginSuccess = JSON.parse(getData) as loginSuccess;
      // 直接使用解析后的数据
      loginParm.setUser_id(susParseData.user_id);
      loginParm.setAccess_token(susParseData.access_token);
      loginParm.setRefresh_token(susParseData.refresh_token);
      loginParm.setId_token(susParseData.id_token);
      loginParm.setToken_type(susParseData.token_type);
      loginParm.setExpires_at(susParseData.expires_at);
     this. logger.info('解析login成功:' + loginParm.getUser_id());

    }catch (error) {
      this. logger.error('解析数据发生错误:'+ error);
      loginParm=new LoginParm() as LoginParm;
    };
    return loginParm;
  }



  handlerLoginSuccessEX(getData:string):LoginModel | null{
    let parsed = JSON.parse(getData) as LoginModel ;
    try {
      const model = new LoginModel(
        parsed.user_id,
        parsed.access_token,
        parsed.refresh_token,
        parsed.id_token,
        parsed.token_type,
        parsed.expires_at
      );
      return model;

    } catch (error) {

      this.logger.error('解析数据发生错误:' + error);
      return null;
    }

  }

}

function  resultRes(result:object,isValid:boolean,errMessage:string):object{
  result['isValid']=isValid;
  result['errorMessage']=errMessage
  return result;

}

export default new ParseAuthModel();

function  parseFailed(resParm:ResParm,error:string){
  let message="解析数据发生错误"

  resParm.setStatusCode(0);
  resParm.setResultCode(0);
  resParm.setMessage(message);
  resParm.setDetailData(error)
}