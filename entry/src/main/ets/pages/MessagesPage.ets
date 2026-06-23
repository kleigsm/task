import { C_BG, C_CARD, C_TEXT1, C_TEXT2, C_TEXT3, C_PRIMARY, C_BORDER,
  S_XS, S_SM, S_MD, S_LG, S_XL, R_MD, R_LG, F_CAPT, F_SM, F_BODY, F_LG } from '../common/Constants'
import { UserManager } from '../common/UserManager'
import { api } from '../common/ApiClient'
import router from '@ohos.router'
import { promptAction } from '@kit.ArkUI'

class ConvItem {
  userId: string = ''
  displayName: string = ''
  avatar: string = ''
  lastMsg: string = ''
  time: string = ''
  unread: number = 0
}

class ChatMsg {
  fromUserId: string = ''
  content: string = ''
  createdAt: string = ''
}

@Entry @Component struct MessagesPage {
  @State conversations: ConvItem[] = []
  @State chatWith: string = ''
  @State chatName: string = ''
  @State messages: ChatMsg[] = []
  @State inputText: string = ''
  private myId: string = UserManager.getInstance().getCurrentUser().id
  private scroller: Scroller = new Scroller()

  aboutToAppear(): void {
    // Check if opened from UserPage with a specific user
    let params = router.getParams() as Record<string, Object>
    if (params && params['chatWith']) {
      this.chatWith = params['chatWith'] as string
      this.chatName = params['chatName'] as string || ''
      if (api.isConnected()) { api.fetchMessages(this.myId, this.chatWith) }
    }
    api.onMessage((type: string, data: Record<string, Object>) => {
      if (type === 'msg:conversations' && data['conversations']) {
        this.conversations = data['conversations'] as ConvItem[]
      }
      if (type === 'msg:messages' && data['messages']) {
        this.messages = data['messages'] as ChatMsg[]
        setTimeout(() => { this.scroller.scrollEdge(Edge.Bottom) }, 100)
      }
      if (type === 'msg:sent' && data['message']) {
        let m = data['message'] as Record<string, Object>
        let cm = new ChatMsg()
        cm.fromUserId = this.myId
        cm.content = m['content'] as string
        cm.createdAt = '刚刚'
        this.messages.push(cm)
        setTimeout(() => { this.scroller.scrollEdge(Edge.Bottom) }, 100)
      }
    })
    if (api.isConnected()) { api.fetchConversations(this.myId) }
  }

  openChat(uid: string, name: string): void {
    this.chatWith = uid; this.chatName = name; this.messages = []
    if (api.isConnected()) { api.fetchMessages(this.myId, uid) }
  }

  sendMsg(): void {
    if (!this.inputText.trim() || !this.chatWith) return
    if (api.isConnected()) { api.sendMessage(this.myId, this.chatWith, this.inputText.trim()) }
    this.inputText = ''
  }

  build() {
    Column() {
      Row() {
        if (this.chatWith) {
          Image($r('sys.symbol.chevron_left')).width(24).height(24).fillColor(C_TEXT1).onClick(() => { this.chatWith = '' })
        }
        Text(this.chatWith ? this.chatName : '私信').fontSize(F_LG).fontColor(C_TEXT1).fontWeight(FontWeight.Bold).layoutWeight(1).textAlign(TextAlign.Center)
        Text('').width(24)
      }.width('100%').padding({ left: S_LG, right: S_LG, top: S_SM + 2, bottom: S_SM }).backgroundColor(C_CARD)

      if (this.chatWith) {
        List({ scroller: this.scroller }) {
          ForEach(this.messages, (m: ChatMsg) => {
            ListItem() {
              Row() {
                if (m.fromUserId === this.myId) Blank()
                Text(m.content).fontSize(F_BODY)
                  .fontColor(m.fromUserId === this.myId ? '#FFFFFF' : C_TEXT1)
                  .padding({ left: S_MD, right: S_MD, top: S_SM, bottom: S_SM }).borderRadius(16)
                  .backgroundColor(m.fromUserId === this.myId ? C_PRIMARY : C_CARD)
                  .constraintSize({ maxWidth: '75%' }).margin({ bottom: S_SM, left: S_LG, right: S_LG })
                if (m.fromUserId !== this.myId) Blank()
              }.width('100%')
            }
          }, (m: ChatMsg, i: number) => i.toString())
        }.layoutWeight(1).width('100%').padding({ top: S_MD })

        Row() {
          TextInput({ placeholder: '输入消息...', text: this.inputText })
            .fontColor(C_TEXT1).fontSize(F_BODY).backgroundColor(C_CARD).borderRadius(20)
            .borderWidth(1).borderColor(C_BORDER).layoutWeight(1).height(40).padding({ left: S_LG })
            .onChange((v: string) => { this.inputText = v }).onSubmit(() => { this.sendMsg() })
          Text('发送').fontSize(F_BODY).fontColor(this.inputText.trim() ? C_PRIMARY : C_TEXT3)
            .margin({ left: S_MD }).fontWeight(FontWeight.Bold).onClick(() => { this.sendMsg() })
        }.width('100%').padding({ left: S_LG, right: S_LG, top: S_SM, bottom: S_SM }).backgroundColor(C_CARD)
      } else {
        List() {
          if (this.conversations.length === 0) {
            ListItem() { Text('暂无消息').fontSize(F_BODY).fontColor(C_TEXT3).width('100%').textAlign(TextAlign.Center).padding(60) }
          }
          ForEach(this.conversations, (c: ConvItem) => {
            ListItem() {
              Row() {
                Text(c.avatar || '👤').fontSize(32).margin({ right: S_MD })
                Column() {
                  Text(c.displayName).fontSize(F_BODY).fontColor(C_TEXT1).fontWeight(FontWeight.Medium)
                  Text(c.lastMsg || '').fontSize(F_SM).fontColor(C_TEXT3).maxLines(1)
                }.layoutWeight(1).alignItems(HorizontalAlign.Start)
                if (c.unread > 0) {
                  Text(c.unread.toString()).fontSize(F_CAPT).fontColor('#FFFFFF').backgroundColor('#FF4757')
                    .borderRadius(8).padding({ left: 6, right: 6, top: 1, bottom: 1 })
                }
              }.width('100%').padding({ left: S_LG, right: S_LG, top: S_MD, bottom: S_MD })
              .onClick(() => { this.openChat(c.userId, c.displayName) })
            }
          }, (c: ConvItem) => c.userId)
        }.layoutWeight(1).width('100%')
      }
    }.width('100%').height('100%').backgroundColor(C_BG)
  }
}
