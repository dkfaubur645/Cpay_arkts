import HttpCreate from '../network/HttpCreate';
import Common from '../comm/Common';
import { http } from '@kit.NetworkKit';

class Verity{
  private result:object=new Map();
  private isValid:boolean=false;
    isLoginPassword(password: string): object {
      // 定义密码的最小长度和最大长度要求，这里假设最小长度为8，最大长度为20
      const minLength = 8;
      const maxLength = 20;

      // 检查密码长度是否在要求范围内
      if (password.length < minLength || password.length > maxLength) {
        let errorMessage:string='密码长度必须在$\{minLength}到$\{maxLength}个字符之间。'
        return resultRes(this.result,this.isValid,errorMessage)
      }

      // 定义变量用于记录是否包含不同类型的字符
      let hasLetter = false;
      let hasDigit = false;
      let hasSpecialChar = false;

      // 定义常见的特殊字符集合，可根据实际需求调整
      const specialChars = "!@#$%^&*()-_=+[{]}\\|;:'\",<.>/?";

      // 遍历密码字符串，检查字符类型
      for (const char of password) {
        if (/[a-zA-Z]/.test(char)) {
          hasLetter = true;
        } else if (/[0-9]/.test(char)) {
          hasDigit = true;
        } else if (specialChars.includes(char)) {
          hasSpecialChar = true;
        }
      }

      // 检查是否同时包含字母、数字和特殊字符
      if (!hasLetter) {
        let errorMessage:string="密码必须包含字母。"
        return resultRes(this.result,this.isValid,errorMessage)
      }
      if (!hasDigit) {
        let errorMessage:string="密码必须包含数字。"
        return resultRes(this.result,this.isValid,errorMessage)
      }
      if (!hasSpecialChar) {
        let errorMessage:string="密码必须包含特殊字符。"
        return resultRes(this.result,this.isValid,errorMessage)
      }

      this.isValid=true;
      let successMessage:string="密码输入正确"
      return resultRes(this.result,this.isValid,successMessage)

    }


  isLoginEmail(account:string):object{
    if(account.includes("@")){
      if (account.split("@")[1].includes(".") && account.split("@")[1].split(".")[1].length > 0) {
        this.result['isValid']=true;
        this.result['errorMessage']=""
        return this.result;
      } else {
        this.result['isValid']=false;
        this.result['errorMessage']="密码必须包含特殊字符。"
        return this.result;
      }
    }
    this.result['isValid']=false;
    this.result['errorMessage']="密码必须包含特殊字符。"
    return this.result;
  }

  isLoginPhone(account:string):boolean{
    let phoneRegex = /^1[3-9]\d{9}$/;
    if (phoneRegex.test(account)) {
      return true;
    } else {
      return false;
    }
  }
  isAccountCheck(account:string):string{
    let login_type:string='';
    if (this.isLoginEmail(account)){
      login_type="email";
    }
    if(this.isLoginPhone(account)){
      login_type="phone";
    }
    return login_type;
  }

  isLoginAccount(account:string,password:string){
      let login_type:string=this.isAccountCheck(account);
      let requestData:Map<string,Object>=new Map();
      requestData['login_id']=account;
      requestData['password']=password;
      requestData['login_type']=login_type;
      HttpCreate.setExtraData(requestData);
      HttpCreate.setUrl(Common.LOGIN_VERITY_URL);
      HttpCreate.setMethod("POST");
      let promise= HttpCreate.request();
      return promise;
  }

   isCheckExpiration(expiresAtStr:string): boolean {
    try{

      if (expiresAtStr) {
        // 将字符串时间转换为日期对象
        const expiresAt = new Date(expiresAtStr);
        // 获取当前时间
        const currentTime = new Date();
        // 比较两个日期对象
        if (expiresAt.getTime() < currentTime.getTime()) {
          return false;
        } else {
          return true;
        }
      }
    }catch (error){
      return false;
    }
    return false;
  }
}

function  resultRes(result:object,isValid:boolean,errMessage:string):object{
    result['isValid']=isValid;
    result['errorMessage']=errMessage
    return result;
}


export default new Verity();