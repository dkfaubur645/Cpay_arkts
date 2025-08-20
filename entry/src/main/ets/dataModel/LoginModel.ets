
export default class LoginModel{
    user_id:string;
  access_token:string;
  refresh_token:string;
  id_token:string;
  token_type:string;
  expires_at:number;
  constructor( user_id:string,
  access_token:string,
  refresh_token:string,
  id_token:string,
  token_type:string,
  expires_at:number){
    this.user_id=user_id;
    this.access_token=access_token;
    this.refresh_token=refresh_token;
    this.id_token=id_token;
    this.token_type=token_type;
    this.expires_at=expires_at;

  }
}
