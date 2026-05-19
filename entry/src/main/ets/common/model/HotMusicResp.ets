export interface HotMusicResp {
	code: number;
	message: string;
	data: HotMusicRespData[];
	count: number;
	start: number;
	total: number;
	title: string;
}
export interface HotMusicRespData {
	sid: string;
	song: string;
	sing: string;
	url: string;
	cover: string;
}