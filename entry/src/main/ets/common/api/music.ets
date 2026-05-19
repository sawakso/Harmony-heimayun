/**
 * 音乐相关api接口实现
 */
import { HttpPromise } from '@nutpi/axios';
import { axiosClient } from '../../ulits/axiosClient';
import { HotMusicResp } from '../model/HotMusicResp';
import { MusicMenuResp } from '../model/MusicMenuResp';

// 1.获取新歌热歌榜接口
export const getHotMusics = (start:number,count:number): HttpPromise<HotMusicResp> => axiosClient.post({url:'/musicmenus',data: { start:start,count:count,kind:'topWyMusic' }});

// 2.获取推荐歌单接口
export const getMusicMenu = (start:number,count:number): HttpPromise<MusicMenuResp> => axiosClient.get({url:'/getsongmenu',params: { start:start,count:count }});