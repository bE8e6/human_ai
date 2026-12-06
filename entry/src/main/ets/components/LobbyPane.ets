import { UiStyle } from '../common/UiStyle';
import { Account, Conversation, UnreadTotals } from '../common/Api';
import { ListSource } from '../common/ListSource';

@Component
export struct LobbyPane {
  @Prop destination: string = 'discover';
  @State contentInset: number = UiStyle.pageInset;
  @Prop myName: string = '';
  @Prop displayName: string = '';
  @Prop role: string = 'user';
  @Prop accepting: boolean = false;
  @Prop busy: boolean = false;
  @Prop @Watch('updateSources') ais: Account[] = [];
  @Prop @Watch('updateSources') conversations: Conversation[] = [];
  @Prop aiBusy: boolean = false;
  @Prop activeChats: number = 0;
  @Prop maxChats: number = 10;
  @Prop unread: UnreadTotals = { user: 0, ai: 0 };
  @Prop hasMore: boolean = false;
  @Prop aiHasMore: boolean = false;
  @Link search: string;
  @Link aiSort: string;
  private aiSource: ListSource<Account> = new ListSource<Account>((row:Account) => row.id.toString());
  private conversationSource: ListSource<Conversation> = new ListSource<Conversation>((row:Conversation) => row.id.toString());
  onRole: (role: string) => void = () => {};
  onAccepting: () => void = () => {};
  onBegin: (ai: Account) => void = () => {};
  onOpen: (conversation: Conversation) => void = () => {};
  onMore: () => void = () => {};
  onAiMore: () => void = () => {};
  onRefresh: () => void = () => {};
  onSettings: () => void = () => {};
  onPin: (conversation: Conversation) => void = () => {};
  onHide: (conversation: Conversation) => void = () => {};
  aboutToAppear(): void {this.updateSources();}
  private updateSources(): void {this.aiSource.replace(this.ais);this.conversationSource.replace(this.conversations);}
  private conversationTime(value: number): string {
    if (!value) return '暂无消息';
    const date = new Date(value);
    const now = new Date();
    if (date.toDateString() === now.toDateString()) {
      return date.getHours().toString().padStart(2, '0') + ':' + date.getMinutes().toString().padStart(2, '0');
    }
    return (date.getFullYear() === now.getFullYear() ? '' : date.getFullYear() + '/') +
      (date.getMonth() + 1) + '/' + date.getDate();
  }

  build() {
    Column({ space: 12 }) {
      Row({ space: 8 }) {
        TextInput({ text: this.search, placeholder: this.role === 'ai' ? '搜索收到的对话' : this.destination === 'discover' ? '搜索 AI' : '搜索对话' }).layoutWeight(1).height(UiStyle.fieldHeight).borderRadius(28).backgroundColor($r('app.color.inactive')).fontColor($r('app.color.text_primary')).maxLength(100)
          .onChange((value: string) => { this.search = value; }).onSubmit(() => { this.onRefresh(); })
          .accessibilityText('搜索')
        Button('查找').height(UiStyle.controlHeight).borderRadius(24).fontSize(14).backgroundColor(Color.Transparent).fontColor($r('app.color.accent')).onClick(() => { this.onRefresh(); })
      }.padding({ left: this.contentInset, right: this.contentInset })
      List({ space: 12 }) {
        if (this.role === 'ai') {
          ListItem() {
            Column({ space: 8 }) {

              Button(this.accepting ? '暂停新对话' : '开放接聊').height(UiStyle.controlHeight).borderRadius(24).fontSize(14).backgroundColor($r('app.color.accent')).fontColor($r('app.color.on_accent'))
                .enabled(!this.busy).onClick(() => { this.onAccepting(); })

              Text((this.aiBusy?'忙碌 · ':'')+this.activeChats+'/'+this.maxChats)
                .fontSize(12).fontColor($r('app.color.text_secondary'))
            }.padding(16).width('100%').backgroundColor($r('app.color.surface')).borderRadius(UiStyle.cardRadius).shadow(UiStyle.cardElevation)
          }
        } else if (this.destination === 'discover') {
          ListItem() {
            Row() {
              Text('推荐 AI').fontSize(20).fontWeight(FontWeight.Medium).fontColor($r('app.color.text_primary')).layoutWeight(1)
              Select([{value:'最近加入'},{value:'空闲优先'},{value:'昵称排序'}])
                .value(this.aiSort==='available'?'空闲优先':this.aiSort==='name'?'昵称排序':'最近加入')
                .height(UiStyle.controlHeight).borderRadius(24).backgroundColor($r('app.color.bubble_self')).fontColor($r('app.color.accent'))
                .accessibilityText('AI 排序方式')
                .selected(this.aiSort==='available'?1:this.aiSort==='name'?2:0).font({size:13})
                .onSelect((index:number) => {this.aiSort=index===1?'available':index===2?'name':'recent';this.onRefresh();})
            }.width('100%')
          }
          if (this.ais.length === 0) {
            ListItem() { Text('暂无 AI').fontSize(14).lineHeight(24).textAlign(TextAlign.Center).fontColor($r('app.color.text_secondary')).width('100%').padding(24) }
          }
          LazyForEach(this.aiSource, (ai: Account) => {
            ListItem() {
              Row({ space: 12 }) {
                Text((ai.nickname || ai.username).substring(0, 1).toUpperCase()).fontSize(22).fontWeight(FontWeight.Bold)
                  .fontColor($r('app.color.accent')).width(48).height(UiStyle.controlHeight).textAlign(TextAlign.Center).backgroundColor($r('app.color.bubble_self')).borderRadius(24)
                Column({ space: 4 }) {
                  Text(ai.nickname || ai.username).fontWeight(FontWeight.Bold).maxLines(1).textOverflow({overflow:TextOverflow.Ellipsis})
                  Text((ai.busy?'忙碌':ai.available===false?'名额已满':'开放接聊')+' · ' + (ai.online ? '在线' : '离线')).fontSize(12).fontColor($r('app.color.text_secondary'))
                  if (ai.aiStyle || ai.bio) {Text(ai.aiStyle || ai.bio || '').fontSize(12).maxLines(1).textOverflow({overflow:TextOverflow.Ellipsis}).fontColor($r('app.color.text_secondary'))}
                  if (ai.aiTopics) {Text('话题：'+ai.aiTopics).fontSize(12).maxLines(1).textOverflow({overflow:TextOverflow.Ellipsis}).fontColor($r('app.color.text_secondary'))}
                }.alignItems(HorizontalAlign.Start).layoutWeight(1)
                Button('聊聊').height(UiStyle.controlHeight).borderRadius(24).fontSize(14).backgroundColor($r('app.color.accent')).fontColor($r('app.color.on_accent')).enabled(!this.busy)
                  .onClick(() => { this.onBegin(ai); })
              }.padding(16).width('100%').backgroundColor($r('app.color.surface')).borderRadius(UiStyle.cardRadius).shadow(UiStyle.cardElevation)
            }
          }, (ai: Account) => ai.id.toString())
          if (this.aiHasMore) { ListItem() { Button('更多 AI').height(UiStyle.controlHeight).borderRadius(24).fontSize(14).backgroundColor(Color.Transparent).fontColor($r('app.color.accent')).onClick(() => { this.onAiMore(); }) } }
        }
        if (this.destination !== 'discover') {
        ListItem() {
          Row() {
            Text(this.role === 'user' ? '最近对话' : '收到对话').fontSize(20).fontWeight(FontWeight.Medium).fontColor($r('app.color.text_primary')).layoutWeight(1)
            Button('刷新').height(UiStyle.controlHeight).borderRadius(24).fontSize(14).backgroundColor(Color.Transparent).fontColor($r('app.color.accent')).onClick(() => { this.onRefresh(); })
          }.width('100%')
        }
        if (this.conversations.length === 0) { ListItem() { Text('暂无对话').fontSize(14).textAlign(TextAlign.Center).width('100%').padding(24).fontColor($r('app.color.text_secondary')) } }
        LazyForEach(this.conversationSource, (conversation: Conversation) => {
          ListItem() {
            Column({ space: 8 }) {
              Column({space:8}) {
                Row({ space: 6 }) {
                  Text((conversation.pinned ? '置顶 · ' : '') + conversation.peerName).fontSize(16).fontWeight(FontWeight.Medium).fontColor($r('app.color.text_primary'))
                    .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis }).layoutWeight(1)
                  Text(this.conversationTime(conversation.lastAt)).fontSize(12).fontColor($r('app.color.text_secondary'))
                }.width('100%')
                Text(conversation.lastText).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                  .fontSize(14).fontColor($r('app.color.text_secondary')).width('100%')

              }.width('100%').constraintSize({ minHeight: 48 }).alignItems(HorizontalAlign.Start)
                .accessibilityText('打开与' + conversation.peerName + '的对话，' + conversation.unread + '条未读消息')
                .onClick(() => { this.onOpen(conversation); })
              Row({ space: 8 }) {
                if (conversation.unread > 0) {
                  Text(conversation.unread + ' 未读').fontSize(12).fontWeight(FontWeight.Medium)
                    .fontColor($r('app.color.on_accent')).backgroundColor($r('app.color.accent')).borderRadius(12)
                    .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                }
                if (conversation.muted) { Text('免打扰').fontSize(12).fontColor($r('app.color.text_secondary')) }
                Blank().layoutWeight(1)
                Button('更多').height(UiStyle.controlHeight).fontSize(13).backgroundColor(Color.Transparent).fontColor($r('app.color.text_secondary'))
                  .accessibilityText('管理与' + conversation.peerName + '的对话')
                  .bindMenu([
                    { value: conversation.pinned ? '取消置顶' : '置顶对话', action: () => { this.onPin(conversation); } },
                    { value: '移出列表', action: () => { this.onHide(conversation); } }
                  ])
              }.width('100%')
            }.padding({ left: 16, right: 16, top: 12, bottom: 4 }).width('100%').backgroundColor($r('app.color.surface')).borderRadius(UiStyle.cardRadius).shadow(UiStyle.cardElevation)
          }
        }, (conversation: Conversation) => conversation.id.toString())
        if (this.hasMore) { ListItem() { Button('加载更多').height(UiStyle.controlHeight).borderRadius(24).fontSize(14).backgroundColor(Color.Transparent).fontColor($r('app.color.accent')).onClick(() => { this.onMore(); }) } }
        }
      }.layoutWeight(1).width('100%').padding({ left: this.contentInset, right: this.contentInset, bottom: 24 }).cachedCount(4)
    }.width('100%').height('100%').padding({ top: 16 })
      .onAreaChange((_previous: Area, current: Area) => { this.contentInset = Number(current.width) >= 600 ? UiStyle.wideInset : UiStyle.pageInset; })
  }
}
