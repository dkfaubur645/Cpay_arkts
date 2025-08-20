class AlertDialog{
  show(uiContext:UIContext,title:string,message:string){
    uiContext.showAlertDialog({
      title:title,
      message:message,
      alignment:DialogAlignment.Bottom,
      offset:{dx:0,dy:-20},

      confirm:{
        value:'OK',
        action:()=>{

        }
      },
      cancel:()=>{

      }
    });
  }
}
export default  new AlertDialog()