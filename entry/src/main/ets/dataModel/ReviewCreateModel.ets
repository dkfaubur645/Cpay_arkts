

export class ReviewCreateModel{
  store_type:string;
  store_id:string;
  user_id:string;
  store_review:ReviewCommModel;

  access_token:string;
  constructor(
    store_type:string,
  store_id:string,
  user_id:string,
  store_review:ReviewCommModel,
  access_token:string) {
    this.store_type=store_type;
    this.store_id=store_id;
    this.user_id=user_id;
    this.store_review=store_review;

    this.access_token=access_token;
  }

}

export class ReviewCommModel{
  rating:number;

  store_tag:string;
  timestamp:string;

  constructor(
    rating:number,
    store_tag:string,
  timestamp:string) {
    this.rating=rating;

    this.store_tag=store_tag;
    this.timestamp=timestamp;
  }

}