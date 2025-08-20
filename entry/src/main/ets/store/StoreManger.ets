import HttpCreate from "../network/HttpCreate";
import { createStoreModel,userStoreInfo,storeInfo ,nearbyStoreInfo,getStoreInfo} from '../dataModel/StoreModel';
import {StoreInfoModel,ReviewModel,TagReviewModel} from '../dataModel/StoreInfoModel';
import comm from "../comm/Common";
import StoreDataMock from '../utils/StoreDataMock';
import { http } from '@kit.NetworkKit';
import { Logger } from '../utils/Logger';

import ParseAuthModel from '../parse/ParseData';
import {ReviewCreateModel,ReviewCommModel} from '../dataModel/ReviewCreateModel';

import { ReviewCreateResponse, ReviewPersonModel,
  ReviewReplyResponse,StoreReviewWithReply}  from '../dataModel/ReviewPersonModel';
import { promptAction } from '@kit.ArkUI';

interface StoreNearbyResponse {
  store_nearby: nearbyStoreInfo[];
}

class StoreManger{
  private logger=new Logger("StoreManger");
  async createStore(access_token: string, store_data: createStoreModel): Promise<nearbyStoreInfo[] | null > {
    const mapData = new Map<string, Object>();
    mapData.set("create_store", store_data.create_store);
    mapData.set("store_list", store_data.store_list);
    mapData.set("user_info", store_data.user_info);

    const _header: Map<string, Object> = new Map();
    _header['Authorization']='Bearer ' + access_token;
    // _header.set('Authorization', 'Bearer ' + access_token);
    this.logger.debug("create _header:" + JSON.stringify(this.mapToObject(_header)));
    HttpCreate.setHeader(_header);

    HttpCreate.setJsonData(this.mapToObject(mapData));
    HttpCreate.setUrl(comm.CREATE_STORE);
    HttpCreate.setMethod("POST");

    try {
      const data: http.HttpResponse = await HttpCreate.request();
      this.logger.debug("create store:" + data.result as string);

      if (data.responseCode === 200) {
        const storeResult = ParseAuthModel.getAuthResponse(data.result as string);
        if (storeResult.statusCode === 201) {
          const detailData = storeResult.detailData as StoreNearbyResponse;

          return detailData.store_nearby;
          } else {
          this.logger.error("Store creation failed: " + storeResult.message);
          return null;
        }
      } else {
        this.logger.error("Server responded with error: " + JSON.stringify(data.result));
        return null;
      }
    } catch (err) {
      this.logger.error("find nearby failed:" + JSON.stringify(err));
      return null;
    }
  }

  async getStoreInfo( store_info: getStoreInfo):Promise<StoreInfoModel | null >{
    const mapData = new Map<string, Object>();
    mapData.set("store_type", store_info.store_type);
    mapData.set("store_id", store_info.store_id);
    mapData.set("user_id", store_info.user_id);
    const _header: Map<string, Object> = new Map();
    _header['Authorization']='Bearer ' + store_info.access_token;
    // _header.set('Authorization', 'Bearer ' + access_token);
    this. logger.debug("create _header:" + JSON.stringify(this.mapToObject(_header)));
    HttpCreate.setHeader(_header);

    HttpCreate.setJsonData(this.mapToObject(mapData));
    HttpCreate.setUrl(comm.STORE_INFO);
    HttpCreate.setMethod("POST");

    try {
      const data: http.HttpResponse = await HttpCreate.request();
      this. logger.debug("create store:" + data.result as string);

      if (data.responseCode === 200) {
        const storeResult = ParseAuthModel.getAuthResponse(data.result as string);
        if (storeResult.statusCode === 201) {
          const detailData = storeResult.detailData as StoreInfoModel;
          this.logger.debug("get store info:" + JSON.stringify(detailData));
          return detailData;
        } else {
          this.logger.error("Store creation failed: " + storeResult.message);
          return null;
        }
      } else {
        this.logger.error("Server responded with error: " + JSON.stringify(data.result));
        return null;
      }
    } catch (err) {
      this.logger.error("find nearby failed:" + JSON.stringify(err));
      return null;
    }
  }

  async submitReview(review:ReviewCreateModel):Promise<TagReviewModel | null >{
     const mapData = new Map<string, Object>();
     mapData.set("store_type", review.store_type);
     mapData.set("store_id", review.store_id);
     mapData.set("user_id", review.user_id);
     mapData.set("store_review", review.store_review);
     const _header: Map<string, Object> = new Map();
     _header['Authorization']='Bearer ' + review.access_token;
     // _header.set('Authorization', 'Bearer ' + access_token);
    this.logger.debug("create _header:" + JSON.stringify(this.mapToObject(_header)));
     HttpCreate.setHeader(_header);
     HttpCreate.setJsonData(this.mapToObject(mapData));
     HttpCreate.setUrl(comm.REVIEW_STORE);
     HttpCreate.setMethod("POST");
     try {
       const data: http.HttpResponse = await HttpCreate.request();
       this.logger.debug("create review :" + data.result as string);

       if (data.responseCode === 200) {
         const storeResult = ParseAuthModel.getAuthResponse(data.result as string);
         if (storeResult.statusCode === 201) {
           const detailData = storeResult.detailData as TagReviewModel;
           this.logger.debug("get store info:" + JSON.stringify(detailData));
           return detailData;
         } else {
           this.logger.error("Store creation failed: " + storeResult.detailData);
           promptAction.showToast({message:JSON.stringify(storeResult.message)})
           return null;
         }
       } else {
         promptAction.showToast({message:JSON.stringify(data.result)})
         this.logger.error("Server responded with error: " + JSON.stringify(data.result));
         return null;
       }
     } catch (err) {
       this.logger.error("find nearby failed:" + JSON.stringify(err));
       promptAction.showToast({message:JSON.stringify(err)})
       return null;
     }

   }

  async reviewPerson(reviews:ReviewPersonModel):Promise<ReviewCreateResponse| ReviewReplyResponse| null >{
     const mapData = new Map<string, Object>();
     mapData.set("store_type", reviews.store_type);
     mapData.set("store_id", reviews.store_id);
     mapData.set("user_id", reviews.user_id);
    if (reviews.review_id) mapData.set("review_id", reviews.review_id);
    // if (reviews.store_review.reply_id) mapData.set("reply_id", reviews.store_review.reply_id);
    // if (reviews.store_review.reply_user) mapData.set("reply_user", reviews.store_review.reply_user);
    mapData.set("store_review", reviews.store_review);
     const _header: Map<string, Object> = new Map();
     _header['Authorization']='Bearer ' + reviews.access_token;
     // _header.set('Authorization', 'Bearer ' + access_token);
    this.logger.debug("create _header:" + JSON.stringify(this.mapToObject(_header)));
     HttpCreate.setHeader(_header);
     HttpCreate.setJsonData(this.mapToObject(mapData));
     HttpCreate.setUrl(comm.REVIEW_PERSON);
     HttpCreate.setMethod("POST");
     try {
       const data: http.HttpResponse = await HttpCreate.request();
       this.logger.debug("create review :" + data.result as string);

       if (data.responseCode === 200) {
         const storeResult = ParseAuthModel.getAuthResponse(data.result as string);
         if (storeResult.statusCode === 201) {
           switch (reviews.store_type){
             case 'review_create':
               return storeResult.detailData as ReviewCreateResponse;
             case 'review_to':
             case 'review_user':
               return storeResult.detailData as ReviewReplyResponse;
             default:
               return null;
           }

         } else {
           this.logger.error("Store creation failed: " + storeResult.message);
           return null;
         }
       } else {
         this. logger.error("Server responded with error: " + JSON.stringify(data.result));
         return null;
       }
     } catch (err) {
       this.logger.error("find nearby failed:" + JSON.stringify(err));
       return null;
     }

   }

  mapToObject(map: Map<string, Object>): Record<string, Object> {
    const obj: Record<string, Object> = {};
    map.forEach((value, key) => {
      obj[key] = value;
    });
    return obj;
  }

  storeData(user_info: userStoreInfo): createStoreModel {
    const storeList: storeInfo[] = StoreDataMock.storeList.map(item => new storeInfo(
      item.store_name,
      item.address,
      item.latitude,
      item.phone_number,
      item.longitude,
      item.category,
      item.price_range,
      item.opening_hours,
      item.district_code,

    ));

    return new createStoreModel("create", storeList, user_info);
  }
}
export default new StoreManger();