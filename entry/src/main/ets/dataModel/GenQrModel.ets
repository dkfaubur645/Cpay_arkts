
export default class GenCodeModel{
  session_key:string;
  access_token:string;
  expiration_time:number;

  constructor(session_key: string, access_token: string, expiration_time: number) {
    this.session_key=session_key;
    this.access_token=access_token;
    this.expiration_time=expiration_time;
  }
}