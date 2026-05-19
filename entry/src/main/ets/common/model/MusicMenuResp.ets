export interface MusicMenuResp {
	code: number;
	message: string;
	data: MusicMenuRespData[];
	count: number;
	start: number;
	total: number;
	title: string;
}
export interface MusicMenuRespDataSongs {
	sid: string;
	song: string;
	sing: string;
	url: string;
	cover: string;
}
export interface MusicMenuRespData {
	title: string;
	cover: string;
	user: string;
	note: string;
	songs: MusicMenuRespDataSongs[];
}