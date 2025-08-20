import { http } from "@kit.NetworkKit";

class HttpCreate{
  private _url: string;
  private _options: http.HttpRequestOptions;
  private _extraData: Map<string,Object>=new Map();
  private _header:Map<string,Object>=new Map();

  constructor() {
    this._url='';
    this._options={
      method:http.RequestMethod.GET,
      extraData:this._extraData,
      header:this._header,
      readTimeout:5000,
      connectTimeout:5000
    };
  };
  setHeader(header:Map<string,Object>){
    this._options.header=header;
  }
  setUrl(url:string){
    this._url=url
  }
  setMethod(method:string){
    switch (method){
      case 'GET':
        this._options.method=http.RequestMethod.GET;
        break;
      case 'POST':
        this._options.method=http.RequestMethod.POST;
        break;



    }
  }


  setExtraData(extraData:Map<string,Object>){
    this._options.extraData=extraData;
  }

  setJsonData(extraData:Record<string, Object>){
    this._options.extraData=extraData;
  }
  setOptions(option:object){
    this._options=option;
  }

  setList(list:number[],flag:number){
    list=[];
    for(let i=0;i<flag;i++){
      list[i]=i
    }
    return list;
  }
  setParameter(keys: string[], values: string[]): Record<string, string> {
    let result: Record<string, string> = {};

    // 确保 keys 和 values 数组长度一致
    if (keys.length !== values.length) {
      throw new Error('keys and values arrays must have the same length');
    }

    for (let i = 0; i < keys.length; i++) {
      let key = keys[i];
      let value = values[i];
      result[key] = value;
    }

    return result;
  }

  request(){
    let httpRequest = http.createHttp();
    let promise=httpRequest.request(this._url,this._options);
    return promise;
  }

}
export default new HttpCreate();