import { getHotMusics, getMusicMenu } from "../../common/api/music"
import { dailyRecommend, recommendList } from "../../type/data"
import recommendDailyType from "../../type/recommendDailyType"
import recommendListType from "../../type/recommendListType"
import { Log } from "../../ulits/logutil"
import { AppStorageV2, promptAction } from '@kit.ArkUI';
import { BusinessError } from "@kit.BasicServicesKit"
import { GlobalMusic } from "../../type/GlobalMusic"
import { avPlayerManage } from "../../ulits/avPlayerMusic"
import { SongItemType } from "../../type/SongItemType"

interface SwiperData{
  id:string;
  cover:string;
  url:string;
  song:string;
  sing:string;
}

@Preview
@Component
struct recommend {
  // 轮播图数据
  @State swiperList: SwiperData[] = []
  @State dailyRecommend: recommendDailyType[] = []
  @State recommendList: recommendListType[] = []

  GlobalMusic:GlobalMusic = AppStorageV2.connect(GlobalMusic,"GlobalMusic",()=> new GlobalMusic())!
  pageStack: NavPathStack = AppStorageV2.connect(NavPathStack,"navStack",()=> new NavPathStack())!
  /**
   * 获取新歌榜
   */
  async getHotMusics() {
    try {
      console.info('获取新歌榜:');

      const res = await getHotMusics(0,30);
      if (res.data.code === 0 && res.data.data) {
        this.swiperList = []
        this.dailyRecommend = []
        for (const it of res.data.data) {
          this.swiperList.push({ id:it.sid, cover:it.cover, url:it.url, song:it.song, sing:it.sing} as SwiperData )
          this.dailyRecommend.push({ id:it.sid, img:it.cover, url:it.url, title:it.song,  type: it.sing,
            author:it.sing,
            top: '#a37862',
            bottom: '#382e2f'} as recommendDailyType )
        }
        this.swiperList.slice(0,6)
      } else {
        promptAction.showToast({
          message: '获取新歌榜失败',
          duration: 2000
        });
      }
    } catch (error) {
      console.error('获取新歌榜失败:', JSON.stringify(error as Error));
      promptAction.showToast({
        message: '获取新歌榜失败',
        duration: 2000
      });
    }
  }

  /**
   * 获取推荐歌单
   */
  getMusicMenus(){
    getMusicMenu(0,20).then((res) => {
      this.recommendList = res.data.data.map((it) => ({
        title: it.title,
        img: it.cover,
        count: `${it.songs.length}`,
        songs: it.songs.map((songItem): SongItemType => ({ // 显式声明返回类型
          img: songItem.cover,
          name: songItem.song,
          author: songItem.sing,
          url: songItem.url,
          id: songItem.sid
        }))
      }as recommendListType)) as recommendListType[]; // 类型断言确保外层匹配
    });
  }

  aboutToAppear(): void {
    //this.dailyRecommend = dailyRecommend
    //this.recommendList = recommendList
    this.getHotMusics()
    this.getMusicMenus()
  }

  @Builder
  naviRow(title: string) {
    Flex({ justifyContent: FlexAlign.SpaceBetween }) {
      Text(title).fontColor("#fff6f5f5").fontSize(18).fontWeight(FontWeight.Bold)
      Image($r("app.media.ic_more")).height(20).fillColor("#ffd6d6d6")
    }.margin(10)
  }

  build() {
    Column() {

      Flex({ justifyContent: FlexAlign.SpaceAround, alignItems: ItemAlign.Center }) {
        Image($r("app.media.ic_search")).height(20).fillColor("#ffa5a5a5")
        TextInput({ placeholder: "基尼太美🧨" }).fontColor("##fff").placeholderColor("#FF696969")
        Image($r("app.media.ic_code")).height(20).fillColor("#ffa5a5a5")
      }
      .backgroundColor("#ff2b2b2b")
      .margin({ left: 10, right: 10, bottom: 10 })
      .padding({ left: 10, right: 10 })
      .borderRadius("50%")

      Swiper() {
        ForEach(this.swiperList, ((item: SwiperData) => {
          Stack({ alignContent: Alignment.Center }) {
            Image(item.cover).width("100%").height("25%").borderRadius(5)
              .zIndex(1)

            // 显示轮播图标题
            Text(item.song)
              .padding(5)
              .margin({ top: 80 })
              .width('100%')
              .height(50)
              .textAlign(TextAlign.Center)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Clip })
              .fontSize(22)
              .fontColor(Color.White)
              .opacity(100)// 设置标题的透明度 不透明度设为100%，表示完全不透明
              .backgroundColor('#808080AA')// 背景颜色设为透明
              .zIndex(2)
          }
          .onClick(()=>{
            //this.GlobalMusic.playList =
            let song = {id:item.id,url:item.url,img:item.cover,name:item.song} as SongItemType
            avPlayerManage.playResources(song)
            this.pageStack.pushPathByName("play",song)
          })

        }))
      }.margin(10).autoPlay(true)

      this.naviRow("每日推荐")

      List() {
        ForEach(this.dailyRecommend, ((item: recommendDailyType) => {
          ListItem() {
            Column() {
              Text(item.type)
                .height("15%")
                .width("100%")
                .backgroundColor(item.top)
                .fontColor(Color.White)
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .padding({ left: 5 })
                .borderRadius({ topLeft: 5, topRight: 5 })

              Image(item.img).objectFit(ImageFit.Fill).height("65%").width("100%")

              Text(item.title)
                .height("20%")
                .width("100%")
                .backgroundColor(item.bottom)
                .fontColor(Color.White)
                .fontSize(13)
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .ellipsisMode(EllipsisMode.END)
                .padding({ left: 5 })
                .borderRadius({ bottomLeft: 5, bottomRight: 5 })

            }.width("40%").height("100%")
            .onClick(()=>{
              //this.GlobalMusic.playList =
              let song = {id:item.id,url:item.url,img:item.img,name:item.title} as SongItemType
              avPlayerManage.playResources(song)
              this.pageStack.pushPathByName("play",song)
            })

          }.margin({ left: 10 })
        }))
      }.scrollBar(BarState.Off)
      .width("100%")
      .height("25%")
      .listDirection(Axis.Horizontal)
      //.border({ width: 1, color: Color.Red }) // 调试用


      this.naviRow("推荐歌单")

      List() {
        ForEach(this.recommendList, ((item: recommendListType) => {
          ListItem() {
            Column() {
              Stack() {
                Image(item.img).objectFit(ImageFit.Fill).height(120).borderRadius(10)
                Text(item.count).fontColor(Color.White).fontSize(12).fontWeight(FontWeight.Bold)
                  .padding(10).position({top:0})
              }.width("30%")

              Text(item.title)
                .fontColor("#ffc8c8c8")
                .fontSize(12)
                .padding(5)
                .width("30%")
                .textAlign(TextAlign.Center)  // 文本自身水平居中
                .maxLines(2)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .ellipsisMode(EllipsisMode.END)
                .margin({top:5})

            }
            .alignItems(HorizontalAlign.Center)
            .onClick(()=>{
              if(item.songs.length > 0){
                this.GlobalMusic.playList = item.songs
                avPlayerManage.playResources(item.songs[0])
                this.pageStack.pushPathByName("play",item.songs[0])
              }
            })
          }.margin({left:10})
        }))
      }
      .listDirection(Axis.Horizontal)
      .width("100%")
      .height("30%")

    }


    .width("100%")
    .height("100%")
  }
}

export default recommend