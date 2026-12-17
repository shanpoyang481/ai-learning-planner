export class SavedPlanEvents {
  static notifyChanged(): void {
    AppStorage.setOrCreate<number>('savedPlanVersion', Date.now());
  }
}
