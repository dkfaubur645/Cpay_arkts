
export class AuthResModel{
  statusCode:number;
  resultCode:number;
  message:string;
  detailData:Object;

  constructor(statusCode:number,resultCode:number,message:string,detailData:Object) {
    this.statusCode=statusCode;
    this.resultCode=resultCode;
    this.message=message;
    this.detailData=detailData;
  }
}
export class AuthResLogSuccessModel{
  user_id:string;
  access_token:string;
  refresh_token:string;
  id_token:string;
  token_type:string;
  expires_at:string;

  constructor(user_id:string,
    access_token:string,
    refresh_token:string,
    id_token:string,
    token_type:string,
    expires_at:string) {
    this.user_id=user_id;
    this.access_token=access_token;
    this.refresh_token=refresh_token;
    this.id_token=id_token;
    this.token_type=token_type;
    this.expires_at=expires_at;
  }
}

export class GenCodeModel{
  session_key:string;
  access_token:string;
  expiration_time:number;

  constructor(session_key: string, access_token: string, expiration_time: number) {
    this.session_key=session_key;
    this.access_token=access_token;
    this.expiration_time=expiration_time;
  }


}

export class WebSocketResModel{
  statusCode:number;
  type:string;
  message:string;
  detailData:object;

  constructor(statusCode:number,type:string,message:string, detailData:object) {
    this.statusCode=statusCode;
    this.type=type;
    this.message=message;
    this.detailData=detailData;
  }
}

