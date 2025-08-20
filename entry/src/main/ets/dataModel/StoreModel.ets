

export  class createStoreModel{
  create_store:string;
  store_list:Array<storeInfo>;
  user_info:userStoreInfo;

  constructor(create_store:string,store_list:Array<storeInfo>,user_info:userStoreInfo) {
    this.create_store=create_store;
    this.store_list=store_list;
    this.user_info=user_info;
  }
}
export  class userStoreInfo{
  user_id:string;
  latitude:number;
  longitude:number;
  radius:number;

  constructor(
    user_id:string,
  latitude:number,
  longitude:number,
  radius:number) {
    this.user_id=user_id;
    this.latitude=latitude;
    this.longitude=longitude;
    this.radius=radius;
  }

}
export  class nearbyStoreInfo{
  store_id:number;
  store_name: string;
  icon:Resource;
  category:String;
  average_rating:number;
  price_range:String;
  opening_hours:String;
  constructor(store_id:number,
  store_name: string,
  icon:Resource,
  category:String,
  average_rating:number,
  price_range:String,
  opening_hours:String) {
    this.store_id=store_id;
    this.store_name=store_name;
    this.icon=icon;
    this.category=category;
    this.average_rating=average_rating;
    this.price_range=price_range;
    this.opening_hours=opening_hours;

  }

}
export class storeInfo{
  store_name: string;
  address: string;
  latitude: number;
  phone_number: number;
  longitude: number;
  category: string;
  price_range: string;
  opening_hours: string;
  district_code: number;


  constructor(
    store_name: string,
    address: string,
    latitude: number,
    phone_number: number,
    longitude: number,
    category: string,
    price_range: string,
    opening_hours: string,
    district_code: number

  ) {

   this.store_name=store_name;
   this.address=address;
   this.latitude=latitude;
   this.longitude=longitude;
   this.phone_number=phone_number;
   this.category=category;
   this.price_range=price_range;
   this.opening_hours=opening_hours;
   this.district_code=district_code;


  }

}

export class getStoreInfo{
  store_type:string;
  store_id:number;
  user_id:string;
  access_token:string
  constructor(store_type:string,
  store_id:number,
  user_id:string,
    access_token:string
  ) {
    this.store_type=store_type;
    this.store_id=store_id;
    this.user_id=user_id
    this.access_token=access_token
  }
}