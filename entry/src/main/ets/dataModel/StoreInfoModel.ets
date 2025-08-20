

export class StoreInfoModel{
  store_id:number;
  store_tag:Array<string>;
  review:Array<ReviewModel>;

  constructor(
    store_id:number,
  store_tag:Array<string>,
  review:Array<ReviewModel>) {
    this.store_id=store_id;
    this.store_tag=store_tag;
    this.review=review;
  }
}


export class ReviewModel{
  review_id:string;
  user_id:string;
  user_name:string;
  comment:string;
  created_at:string;
  reply_review:Array<ReplyModel>;
  constructor(
  review_id:string,
    user_id:string,
  user_name:string,
  comment:string,
    created_at:string,
    reply_review:Array<ReplyModel>
  ) {
    this.review_id=review_id;
    this.user_id=user_id;
    this.user_name=user_name;
    this.comment=comment;
    this.created_at=created_at;
    this.reply_review=reply_review;
  }
}
export class ReplyModel {
  reply_id: string;
  user_id: string;
  user_name: string;
  comment: string;
  reply_user: string | null;
  created_at: string;

  constructor(
    reply_id: string,
    user_id: string,
    user_name: string,
    comment: string,
    reply_user: string | null,
    created_at: string
  ) {
    this.reply_id = reply_id;
    this.user_id = user_id;
    this.user_name = user_name;
    this.comment = comment;
    this.reply_user = reply_user;
    this.created_at = created_at;
  }

}
export  class TagReviewModel{
  store_id:string;
  user_id:string;
  rating:number;
  comment:string;
  created_at:string;

  constructor(  store_id:string,
    user_id:string,
  rating:number,
  comment:string,
  created_at:string) {
    this.store_id=store_id;
    this.user_id=user_id;
    this.rating=rating;
    this.comment=comment;
    this.created_at=created_at;
  }
}