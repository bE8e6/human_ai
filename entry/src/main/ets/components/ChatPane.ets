import { UiStyle } from '../common/UiStyle';
import { MessageSource, MessageRow } from '../common/MessageSource';

@Component
export struct ChatPane {
  source: MessageSource = new MessageSource();
  scroller: Scroller = new Scroller();
  @Prop myId: number = 0;
  @Prop peerName: string = '';
  @Prop role: string = 'user';
  @Prop hasEarlier: boolean = false;
  @Prop loading: boolean = false;
  @Prop initialLoading: boolean = false;
  @Prop messagesReady: boolean = false;
  @Prop blocked: boolean = false;
  @Prop selfBlocked: boolean = false;
  @Prop peerUnavailable: boolean = false;
  @Prop muted: boolean = false;
  @Prop newCount: number = 0;
  @Prop peerReadId: number = 0;
  @Prop rowCount: number = 0;
  @Link draft: string;
  onBack: () => void = () => {};
  onEarlier: () => void = () => {};
  onSend: () => void = () => {};
  onRetry: (clientId: string) => void = () => {};
  onDraft: (value: string) => void = () => {};
  onVisible: (start: number,end: number) => void = () => {};
  onBottom: () => void = () => {};
  onBlock: (blocked: boolean) => void = () => {};
  onMute: () => void = () => {};
  onReportMessage: (messageId:number) => void = () => {};
  private historyGesture: boolean = false;

  build() {
    Column() {
      Row({ space: 12 }) {
        Button('返回').height(UiStyle.controlHeight).borderRadius(24).fontSize(14).backgroundColor(Color.Transparent).fontColor($r('app.color.accent')).onClick(() => { this.onBack(); })
        Column({ space: 4 }) {
          Text(this.peerName).fontSize(20).fontWeight(FontWeight.Medium).fontColor($r('app.color.text_primary')).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(this.role === 'user' ? '真人 AI' : 'AI 身份').fontSize(12)
            .fontColor($r('app.color.text_secondary'))
        }.alignItems(HorizontalAlign.Start).layoutWeight(1)
        Button('更多').height(UiStyle.controlHeight).fontSize(14).backgroundColor(Color.Transparent).fontColor($r('app.color.text_secondary'))
          .accessibilityText('聊天设置').bindMenu([
            { value: this.muted ? '恢复提醒' : '免打扰', action: () => { this.onMute(); } },
            { value: this.selfBlocked ? '解除拉黑' : '拉黑对方', action: () => { this.onBlock(!this.selfBlocked); } }
          ])
      }.width('100%').padding(12).backgroundColor($r('app.color.surface'))
      if (this.blocked) {
        Text(this.selfBlocked ? '已拉黑' : '被拉黑')
          .fontSize(12).fontColor($r('app.color.error')).padding(12)
      }
      if (this.peerUnavailable) {Text('账号停用').fontSize(12).fontColor($r('app.color.error')).padding(6)}
      if (this.hasEarlier) { Button(this.loading ? '加载中…' : '更早消息').height(UiStyle.controlHeight).borderRadius(24).fontSize(14).backgroundColor(Color.Transparent).fontColor($r('app.color.accent')).enabled(!this.loading).onClick(() => { this.onEarlier(); }) }
      List({ space: 12, scroller: this.scroller }) {
        if (this.rowCount === 0) {
          ListItem() { Text(this.initialLoading ? '加载中…' : this.messagesReady?'开始聊天':'连接失败').fontColor($r('app.color.text_secondary')) }
        }
        LazyForEach(this.source, (message: MessageRow) => {
          ListItem() {
            Row() {
              if (message.senderId === this.myId) { Blank().layoutWeight(1) }
              Column({ space: 6 }) {
                Text(message.senderId === this.myId ? '我' : this.peerName).fontSize(12).fontColor($r('app.color.text_secondary'))
                Text(message.text).fontSize(16).fontColor($r('app.color.text_primary')).width('100%')
                  .copyOption(CopyOptions.LocalDevice).accessibilityText(message.text)
                Text(new Date(message.createdAt).toLocaleString()).fontSize(12).fontColor($r('app.color.text_secondary'))
                if (message.senderId === this.myId) {
                  Text(message.state === 'failed' ? '发送失败' : message.state === 'queued' || message.state === 'sending' ? '发送中…' : message.id <= this.peerReadId ? '已读' : '已发送')
                    .fontSize(12).fontColor(message.state === 'failed' ? $r('app.color.error') : $r('app.color.text_secondary'))
                  if (message.state === 'failed') {
                    Button('重试').height(UiStyle.controlHeight).borderRadius(24).fontSize(14).backgroundColor(Color.Transparent).fontColor($r('app.color.accent')).fontSize(12).enabled(!this.blocked && !this.peerUnavailable)
                      .onClick(() => { this.onRetry(message.clientMessageId || ''); })
                  }
                }
              }.alignItems(HorizontalAlign.Start).padding(16).width('82%')
                .backgroundColor(message.senderId === this.myId ? $r('app.color.bubble_self') : $r('app.color.surface'))
                .borderRadius(message.senderId === this.myId ? { topLeft: 20, topRight: 20, bottomLeft: 20, bottomRight: 4 } :
                  { topLeft: 20, topRight: 20, bottomLeft: 4, bottomRight: 20 })
                .bindMenu([
                  { value: '举报消息', enabled: message.senderId !== this.myId && !message.redacted,
                    action: () => { this.onReportMessage(message.id); } }
                ])
              if (message.senderId !== this.myId) { Blank().layoutWeight(1) }
            }.width('100%')
          }
        }, (message: MessageRow) => message.clientMessageId ? 'client:' + message.senderId + ':' + message.clientMessageId : 'server:' + message.id)
      }.layoutWeight(1).width('100%').padding({ left: 12, right: 12 }).cachedCount(6)
        .maintainVisibleContentPosition(true).onScrollIndex((start: number, end: number) => { this.onVisible(start,end); })
        .onWillScroll((offset: number, state: ScrollState, source: ScrollSource) => {
          if (source===ScrollSource.DRAG || source===ScrollSource.FLING || source===ScrollSource.OTHER_USER_INPUT ||
            source===ScrollSource.SCROLL_BAR || source===ScrollSource.SCROLL_BAR_FLING) this.historyGesture=true;
          else if (source===ScrollSource.SCROLLER || source===ScrollSource.SCROLLER_ANIMATION) this.historyGesture=false;
          return { offsetRemain: offset };
        })
        .onReachStart(() => {
          const gesture=this.historyGesture;this.historyGesture=false;
          if (gesture && this.hasEarlier && !this.loading && !this.initialLoading && this.messagesReady) this.onEarlier();
        }).onScrollStop(() => {this.historyGesture=false;})
      if (this.newCount > 0) { Button('新消息 ' + this.newCount).height(UiStyle.controlHeight).borderRadius(24).fontSize(14).backgroundColor(Color.Transparent).fontColor($r('app.color.accent')).onClick(() => { this.onBottom(); }) }
      Row({ space: 8 }) {
        TextArea({ text: this.draft, placeholder: this.blocked || this.peerUnavailable ? '禁止发送' : '消息' })
          .borderRadius(24).backgroundColor($r('app.color.inactive')).fontColor($r('app.color.text_primary'))
          .maxLength(2000).layoutWeight(1).constraintSize({ minHeight: 48, maxHeight: 120 })
          .enabled(!this.blocked && !this.peerUnavailable).onChange((value: string) => { this.onDraft(value); }).accessibilityText('聊天输入框')
        Button('发送').height(UiStyle.controlHeight).borderRadius(24).fontSize(14).backgroundColor($r('app.color.accent')).fontColor($r('app.color.on_accent')).enabled(!this.blocked && !this.peerUnavailable && this.draft.trim().length > 0)
          .onClick(() => { this.onSend(); })
      }.width('100%').padding(16).backgroundColor($r('app.color.surface'))
    }.height('100%').width('100%')
  }
}
