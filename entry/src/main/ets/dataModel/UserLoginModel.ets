export default class UserLoginModel{
   login_id:string;
   login_type:string;

  constructor(login_id:string,login_type:string) {
    this.login_id=login_id;
    this.login_type=login_type;
  }

}