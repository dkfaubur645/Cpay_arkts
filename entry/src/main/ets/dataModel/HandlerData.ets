
export class LoginParm{
  private _user_id: number = 0;

  public setUser_id(value: number) {
    this._user_id = value;
  }

  public getUser_id(): number {
    return this._user_id;
  }

  private _access_token: string = '';

  public setAccess_token(value: string) {
    this._access_token = value;
  }

  public getAccess_token(): string {
    return this._access_token;
  }

  private _refresh_token: string = '';

  public setRefresh_token(value: string) {
    this._refresh_token = value;
  }

  public getRefresh_token(): string {
    return this._refresh_token;
  }

  private _id_token: string = '';

  public setId_token(value: string) {
    this._id_token = value;
  }

  public getId_token(): string {
    return this._id_token;
  }

  private _token_type: string = '';

  public setToken_type(value: string) {
    this._token_type = value;
  }

  public getToken_type(): string {
    return this._token_type;
  }

  private _expires_at: string = '';

  public setExpires_at(value: string) {
    this._expires_at = value;
  }

  public getExpires_at(): string {
    return this._expires_at;
  }

}
export class GenParm{
  private session_key: string = '';

  public setSession_key(value: string) {
    this.session_key = value;
  }

  public getSession_key(): string {
    return this.session_key;
  }

  private access_token: string = '';

  public setAccess_token(value: string) {
    this.access_token = value;
  }

  public getAccess_token(): string {
    return this.access_token;
  }

  private expiration_time: number = 0;

  public setExpiration_time(value: number) {
    this.expiration_time = value;
  }

  public getExpiration_time(): number {
    return this.expiration_time;
  }
}
export class ResParm{


  private statusCode: number=0;

  public setStatusCode(value: number) {
    this.statusCode = value;
  }

  public getStatusCode(): number {
    return this.statusCode;
  }
  private resultCode: number=0;

  public setResultCode(value: number) {
    this.resultCode = value;
  }

  public getResultCode(): number {
    return this.resultCode;
  }
  private message: string='';

  public setMessage(value: string) {
    this.message = value;
  }

  public getMessage(): string {
    return this.message;
  }

  private detailData: string = '';

  public setDetailData(value: string) {
    this.detailData = value;
  }

  public getDetailData(): string {
    return this.detailData;
  }

}


