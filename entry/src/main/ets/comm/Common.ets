
export default class  Common{
  //data Name
  static readonly LoginSuccessDataName:string="loginData";
  //LoginSuccess Key
  static readonly  loginSuccessKey:string="loginAccessKey";


  //router 路径
  //主页面
  static readonly MainPage:string ="pages/MainPage";
  //Qr登录页面
  static readonly QrcodePage:string ="pages/QrcodePage";
  //setting界面
  static readonly Setting:string ="pages/SettingPage";
  //通知界面
  static readonly Notice:string=  "pages/NoticePage";
  //商店详细信息
  static  readonly StoreInfo:string="pages/StoreAppPage";
  //通知详细信息
  static readonly NoticeDetail:string="pages/noticeView/NoticeDetails";
  //Music详细
  static readonly MusicPage:string= "pages/MusicPageLoading";


  //QRCode 生成
  static readonly BASE_auth_URL='http://apac-edu.com/';
  static readonly Real_Phone_URL='http://192.168.43.248:80/';
  static readonly GEN_QR_URL=this.BASE_auth_URL+"api/gen";
  static readonly VERITY_QR_URL=this.BASE_auth_URL+"api/verity/";
  static readonly LOGIN_VERITY_URL=this.BASE_auth_URL+'api/login'
  static readonly QR_SHOW_URL=this.BASE_auth_URL+"qr/";
  static readonly LOGOUT_URL=this.BASE_auth_URL+"api/logout";
  static readonly REFRESH_URL=this.BASE_auth_URL+"api/refresh_token";
  static readonly CHECK_TOKEN_VALID_URL=this.BASE_auth_URL+"api/check_valid_token";
  static readonly QR_OPEN_URL=this.Real_Phone_URL+"api/v1/user/login/callback?session_id=";
  static readonly WEBSOCKET_URL='ws://apac-edu.com/api/ws/device/';

  static readonly GET_TOKEN_URL=this.BASE_auth_URL+"api/device_token";
  //store创建和附近店铺
  static readonly CREATE_STORE=this.BASE_auth_URL+"store/create/";
  //获取store详细信息
  static readonly STORE_INFO=this.BASE_auth_URL+"store/info/";
  //评论店铺
  static readonly REVIEW_STORE=this.BASE_auth_URL+"store/review/";

  //评论系统
  static readonly REVIEW_PERSON=this.BASE_auth_URL+"store/preview/";
  //获取通知消息
  static readonly GET_NOTICE=this.BASE_auth_URL+"api/notification"


  //评论类型
  static readonly REVIEW_TYPE_1="review_create";
  static readonly REVIEW_TYPE_2="review_to";
  static readonly REVIEW_TYPE_3="review_user";
   //HMkit location
  static LOCATING_TIMEOUT_MS: number = 10000;

  /**
   * locatingPriority
   *
   *
   *
   */
  static readonly FULL_PARENT:string='100%';
  static readonly INPUT_ACCOUNT_LENGTH: number=20;
  static readonly INPUT_PASSWORD_LENGTH: number=20;
  static readonly  BUTTON_WIDTH: Length='86.7%';

  static PRIORITY_LOCATING_SPEED: number = 0x502;

  static readonly COMMON_SPACE: number = 12;

  static readonly GRID_FOUR_COLUMNS: string = '1fr 1fr 1fr 1fr';
  static readonly GRID_TWO_ROWS: string = '1fr 1fr';
  static readonly GRID_TWO_COLUMNS: string = '1fr 1fr';
  static readonly GRID_THREE_ROWS: string = '1fr 1fr 1fr';
}


