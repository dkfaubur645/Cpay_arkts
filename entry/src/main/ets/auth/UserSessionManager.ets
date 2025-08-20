
import comm from "../comm/Common";
import { Logger } from '../utils/Logger';
import dataPreference from "../storage/DataPreferences";
import LoginModel from '../dataModel/LoginModel';
import AuthRequest from '../auth/AuthRequst';
import { PersonModel } from '../dataModel/PersonModel';
import { preferences } from '@kit.ArkData';

export default class UserSessionManager {
  private logger=new Logger("UserSessionManager");
  private getPersonModel?: PersonModel; // 用户信息缓存
  private initializingPromise?: Promise<void>; // 初始化任务
  private personModelReady?: (value: void) => void;
  private personModelLoaded: Promise<void>; // 表示用户信息是否已加载完成

  constructor() {
    this.personModelLoaded = new Promise(resolve => {
      this.personModelReady = resolve;
    });
  }

  async initialize(dataPre: preferences.Preferences): Promise<void> {
    if (!this.initializingPromise) {
      this.initializingPromise = this._doInitialize(dataPre);
    }
    return this.initializingPromise;
  }

  private async _doInitialize(dataPre: preferences.Preferences): Promise<void> {
    const loginAccess = dataPreference.getData(comm.loginSuccessKey) as LoginModel;
    await this.loadPersonData(loginAccess);

    dataPre.on('change', async (key: string) => {
      this.logger.debug("当前key值：" + key);
      if (key === comm.loginSuccessKey) {
        const newLoginAccess = dataPreference.getData(comm.loginSuccessKey) as LoginModel;
        await this.loadPersonData(newLoginAccess);
      }
    });
  }

  private async loadPersonData(loginAccess: LoginModel): Promise<void> {
    if (!loginAccess) return;

    this.logger.debug("获取服务器的信息：" + JSON.stringify(loginAccess));
    this.logger.debug("获取到刷新的token：" + loginAccess.refresh_token);

    let result: PersonModel | null = await AuthRequest.requestAccessTokenValidEx(
      loginAccess.user_id,
      loginAccess.access_token
    );

    if (result && Object.keys(result).length > 0) {
      this.getPersonModel = result;
      this.personModelReady?.(); // 标记已加载
    } else {
      const newLoginModel: LoginModel | null = await AuthRequest.refresh_token(loginAccess);
      this.logger.debug("刷新后的登录信息：" + JSON.stringify(newLoginModel));
      if (newLoginModel) {
        dataPreference.saveData(comm.loginSuccessKey, newLoginModel);
        // 等待触发的 on-change 中再次拉取
        // 不直接 resolve，等待 reload 完成
      }
    }
  }
  /** 异步获取用户信息，保证数据加载完成 */
  async getPersonInfo(): Promise<PersonModel | undefined> {
    await this.personModelLoaded; // 等待用户数据加载完成
    return this.getPersonModel;
  }
}
