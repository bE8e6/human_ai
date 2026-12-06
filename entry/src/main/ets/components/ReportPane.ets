import { UiStyle } from '../common/UiStyle';
@Component
export struct ReportPane {
  @Prop peerName: string = '';
  @Prop busy: boolean = false;
  @Link category: string;
  @Link reason: string;
  private categories: string[] = ['harassment','hate','sexual','scam','privacy','other'];
  onBack: () => void = () => {};
  onSubmit: () => void = () => {};
  onPolicy: () => void = () => {};
  build() {
    Scroll() {
      Column({space:16}) {
        Row({space:12}) {
          Button('返回聊天').height(UiStyle.controlHeight).borderRadius(24).fontSize(14).backgroundColor(Color.Transparent).fontColor($r('app.color.accent')).onClick(() => {this.onBack();})
          Text('举报消息').fontSize(24).fontWeight(FontWeight.Bold)
        }.width('100%')
        Text(this.peerName).fontSize(16)
        Text('分类').fontSize(14).fontColor($r('app.color.text_primary'))
        Select([{value:'骚扰'},{value:'辱骂与仇恨'},{value:'不当内容'},{value:'诈骗'},{value:'侵犯隐私'},{value:'其他'}])
          .selected(this.categories.indexOf(this.category)).width('100%').enabled(!this.busy)
          .onSelect((index:number) => {this.category=this.categories[index];}).accessibilityText('举报分类')
        Text('补充原因').fontSize(14).fontColor($r('app.color.text_primary'))
        TextArea({text:this.reason,placeholder:'补充原因'}).maxLength(300).height(150).borderRadius(12).backgroundColor($r('app.color.inactive')).fontColor($r('app.color.text_primary')).enabled(!this.busy)
          .onChange((value:string) => {this.reason=value;}).accessibilityText('举报补充原因')

        Button('隐私规则').height(UiStyle.controlHeight).borderRadius(24).fontSize(14).backgroundColor(Color.Transparent).fontColor($r('app.color.accent')).enabled(!this.busy).onClick(() => {this.onPolicy();})
        Button('提交举报').height(UiStyle.controlHeight).borderRadius(24).fontSize(14).backgroundColor(Color.Transparent).fontColor($r('app.color.accent')).enabled(!this.busy).backgroundColor($r('app.color.accent')).fontColor($r('app.color.on_accent')).onClick(() => {this.onSubmit();})
      }.padding(24).width('100%').alignItems(HorizontalAlign.Start)
    }.width('100%').height('100%')
  }
}
