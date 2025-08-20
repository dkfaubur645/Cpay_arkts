import { abilityAccessCtrl, bundleManager, common, Permissions } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';

const DOMAIN: number = 0x0000;
const TAG: string = "PermissionsUtil";
class PermissionsUtil {
    async checkPermissionGrant(permission: Permissions) :Promise<abilityAccessCtrl.GrantStatus>{
      let atManager: abilityAccessCtrl.AtManager = abilityAccessCtrl.createAtManager();
      let grantStatus: abilityAccessCtrl.GrantStatus = abilityAccessCtrl.GrantStatus.PERMISSION_DENIED;
      // 获取应用程序的accessTokenID
      let tokenId: number = 0;
      try{
        let  bundleInfo:bundleManager.BundleInfo=
          await bundleManager.getBundleInfoForSelf(bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION);
        let appInfo: bundleManager.ApplicationInfo = bundleInfo.appInfo;
        tokenId = appInfo.accessTokenId;
      }catch (error){
        const err: BusinessError = error as BusinessError;
        hilog.error(DOMAIN, TAG, `Failed to get bundle info for self. Code is ${err.code}, message is ${err.message}`);

      }

      // 校验应用是否被授予权限
      try {
        grantStatus = await atManager.checkAccessToken(tokenId, permission);
      } catch (error) {
        const err: BusinessError = error as BusinessError;
        hilog.error(DOMAIN, TAG, `Failed to check access token. Code is ${err.code}, message is ${err.message}`);
      }
      return  grantStatus;
   }

  // 使用UIExtensionAbility：将common.UIAbilityContext 替换为common.UIExtensionContext
  reqPermissionsFromUser(permissions: Array<Permissions>, context: common.UIAbilityContext): void {
    let atManager: abilityAccessCtrl.AtManager = abilityAccessCtrl.createAtManager();
    // requestPermissionsFromUser会判断权限的授权状态来决定是否唤起弹窗
    atManager.requestPermissionsFromUser(context, permissions).then((data) => {
      let grantStatus: Array<number> = data.authResults;
      let length: number = grantStatus.length;
      for (let i = 0; i < length; i++) {
        if (grantStatus[i] === 0) {
          // 用户授权，可以继续访问目标操作
          hilog.debug(DOMAIN, TAG, "授权成功，可以访问蓝牙服务")
        } else {
          // 用户拒绝授权，提示用户必须授权才能访问当前页面的功能，并引导用户到系统设置中打开相应的权限
          hilog.warn(DOMAIN, TAG, "用户拒绝授权，无法访问蓝牙服务")
          this.reqPermissionOnSetting(permissions, context)
          return;
        }
      }
      // 授权成功
    }).catch((err: BusinessError) => {
      hilog.error(DOMAIN, TAG,
        `Failed to request permissions from user. Code is ${err.code}, message is ${err.message}`);
    })
  }

  async checkPermissions(permissions: Array<Permissions>): Promise<void> {
    let grantStatus: abilityAccessCtrl.GrantStatus = await this.checkPermissionGrant(permissions[0]);
    hilog.debug(DOMAIN, TAG, "蓝牙权限状态：" + grantStatus)
    if (grantStatus === abilityAccessCtrl.GrantStatus.PERMISSION_GRANTED) {
      // 已经授权，可以继续访问目标操作
      hilog.debug(DOMAIN, TAG, '拥有蓝牙权限，可直接访问')
    } else {
      // 申请权限
      this.reqPermissionsFromUser(permissions, getContext() as common.UIAbilityContext)
    }
  }

  async reqPermissionOnSetting(permissions: Array<Permissions>, context: common.UIAbilityContext) {
    let atManager: abilityAccessCtrl.AtManager = abilityAccessCtrl.createAtManager();
    atManager.requestPermissionOnSetting(context, permissions).then((data: Array<abilityAccessCtrl.GrantStatus>) => {
      hilog.debug(DOMAIN, TAG, 'data:' + JSON.stringify(data));
    }).catch((err: BusinessError) => {
      hilog.error(DOMAIN, TAG, 'data:' + JSON.stringify(err));
    });
  }
}

let permissionsUtil = new PermissionsUtil()

export default permissionsUtil as PermissionsUtil;