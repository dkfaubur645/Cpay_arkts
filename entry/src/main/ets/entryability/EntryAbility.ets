import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { Logger } from '../utils/Logger';
import { pushService } from '@kit.PushKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { url } from '@kit.ArkTS';
export default class EntryAbility extends UIAbility {
    private logger=new Logger("EntryAbility")
    private TAG:string="EntryAbility";
    private fm:number=0x0000;
    funcAbilityWant: Want | undefined = undefined;
    uiContext: UIContext | undefined = undefined;

    async onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): Promise<void> {
        hilog.info(this.fm, 'testTag', '%{public}s', 'Ability onCreate');
        // 获取UIAbility实例的上下文
        try {
            const pushToken: string = await pushService.getToken();
            hilog.info(this.fm, this.TAG, 'Succeeded in getting push token'+pushToken);
        } catch (err) {
            let e: BusinessError = err as BusinessError;
            hilog.error(this.fm, this.TAG, 'Failed to get push token: %{public}d %{public}s', e.code, e.message);
        }
        // 上报Push Token并上报到您的服务端
        let uri = want?.uri;
        hilog.info(this.fm, this.TAG, 'getURi:'+uri);
        if (uri) {
            // 从链接中解析query参数，拿到参数后，开发者可根据自己的业务需求进行后续的处理。
            let urlObject = url.URL.parseURL(want?.uri);
            let action = urlObject.params.get('action');
            // 例如，当action为showall时，展示所有的节目。
            hilog.info(this.fm, this.TAG, 'Succeeded in getting push token'+action);
        }

    }
    onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): void {
        this.logger.debug("获取当前的context："+JSON.stringify(want?.parameters?.router && want.parameters.router))
    }

    onDestroy(): void {
        hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onDestroy');
    }

    onWindowStageCreate(windowStage: window.WindowStage): void {
        // Main window is created, set main page for this ability
        hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

        windowStage.loadContent('pages/SplashPage', (err) => {
            if (err.code) {
                hilog.error(0x0000, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err) ?? '');
                return;
            }
            hilog.info(0x0000, 'testTag', 'Succeeded in loading the content.');
        });
    }

    onWindowStageDestroy(): void {
        // Main window is destroyed, release UI related resources
        hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
    }

    onForeground(): void {
        // Ability has brought to foreground
        hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onForeground');
    }

    onBackground(): void {
        // Ability has back to background
        hilog.info(0x0000, 'testTag', '%{public}s', 'Ability onBackground');
    }
};
