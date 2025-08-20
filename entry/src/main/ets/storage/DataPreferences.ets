import { preferences } from '@kit.ArkData';
import { Logger } from '../utils/Logger';
import { BusinessError } from '@kit.BasicServicesKit';
import LoginModel from '../dataModel/LoginModel';

type ChangeCallback = (newValue: Object) => void;
let  dataPreferences: preferences.Preferences | null = null;
class DataPreferences{
  private logger=new Logger("DataPreferences");
  private static observers: Map<string, (key: string) => void> = new Map();


  preferenceInit(context:Context,dataName:string){
      let options: preferences.Options = { name:dataName };
       dataPreferences =  preferences.getPreferencesSync(context, options)
      return dataPreferences;
    }
    saveData(key: string, value: Object) {
    if (dataPreferences!= null) {
      dataPreferences.putSync(key, value);
      this.logger.info("saveValue:"+value);
      dataPreferences.flush();
    }else {
      this. logger.error("save dataPreferences null");
    }
  }
  getData(key: string): Object {

    if (dataPreferences != null ) {
      let getValue = dataPreferences.getSync(key, false) as Object;
      this.logger.info("getValue:" + getValue);
      return getValue;
    } else {
      this.logger.error("get dataPreferences null");
      return '';
    }
  }

  update(key:string,value:Object){

    let observer = (key: string) => {
      this.logger.debug("当前获取的值key："+JSON.stringify(key))
    }
    if(dataPreferences!=null){
      dataPreferences.on('change', observer);
      dataPreferences.putSync(key, value);
      dataPreferences.flush((err: BusinessError) => {
        if (err) {
          console.error("Failed to flush. Cause: " + err);
          return;
        }
        console.info("Succeeded in flushing.");
      })
    }

  }


  updateLoginKey(loginModel:LoginModel){
    let observer = (data: Record<string, preferences.ValueType>) => {
      this.logger.debug("当前获取的值key："+JSON.stringify(data))
      for (const keyValue of Object.entries(data)) {
        console.info(`observer : ${keyValue}`)
      }
      console.info("The observer called.")
    }
    let keys = ['user_id','access_token', 'refresh_token','id_token','expires_at']
    if(dataPreferences!=null){
      dataPreferences.on('dataChange', keys, observer);
      dataPreferences.putSync('access_token', loginModel.access_token);
      dataPreferences.putSync('refresh_token', loginModel.refresh_token);
      dataPreferences.putSync('id_token', loginModel.id_token);
      dataPreferences.putSync('expires_at', loginModel.expires_at);
      dataPreferences.flush((err: BusinessError) => {
        if (err) {
          console.error("Failed to flush. Cause: " + err);
          return;
        }
        console.info("Succeeded in flushing.");
      })
    }
  }
  delData(key:string){
    if(dataPreferences!=null){
      dataPreferences.deleteSync(key);
      dataPreferences.flush();
    }
  }
}

export default new DataPreferences();